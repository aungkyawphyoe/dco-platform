import 'dart:convert';
import 'dart:io';

import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/sync/outbox_writer.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/widgets/custom_floating_nav_bar.dart';
import 'package:dco_mobile/features/documents/data/repositories/document_repository_impl.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:dco_mobile/features/expenses/domain/entities/expense.dart';
import 'package:dco_mobile/features/fuel/domain/entities/fuel_catalog_type.dart';
import 'package:dco_mobile/features/receipts/data/receipt_files.dart';
import 'package:dco_mobile/features/receipts/domain/receipt_handoff.dart';
import 'package:dco_mobile/features/receipts/presentation/receipt_review.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main(){
  group('offline receipt',(){
    late AppDatabase db;
    late File file;
    late ReceiptStore store;
    final draft=ReceiptParser().parse('West Parking\nParking fee 3000\nTotal 3000',catalog:[]);
    setUp(()async{
      db=AppDatabase(NativeDatabase.memory());
      store=ReceiptStore(db,'owner',null,'vehicle');
      final dir=await Directory.systemTemp.createTemp('receipt-test');
      addTearDown(()=>dir.delete(recursive:true));
      file=await File('${dir.path}/test.pdf').writeAsString('%PDF-test');
    });
    tearDown(()=>db.close());
    test('resumes only in the same scope and protects an edited draft against stale saves',()async{
      final revision=await store.checkpoint(draft:draft,path:file.path,page:2);
      final restored=jsonDecode((await ReceiptStore(db,'owner',null,'vehicle').read())!);
      expect(ReceiptStore.decode(restored).items,draft.items);
      expect(restored['page'],2);
      expect(await ReceiptStore(db,'other',null,'vehicle').read(),isNull);
      expect(await ReceiptStore(db,'owner','fleet','vehicle').read(),isNull);
      expect(await ReceiptStore(db,'owner',null,'other').read(),isNull);
      final updated=await store.checkpoint(draft:draft,path:file.path,previous:revision);
      await expectLater(store.consume(revision),throwsStateError);
      await store.discard(updated);
      expect(await file.exists(),isFalse);
      expect(await db.select(db.outboxEntries).get(),isEmpty);
    });
    test('failed transaction preserves receipt and retry writes one expense and one linked document',()async{
      final revision=await store.checkpoint(draft:draft,path:file.path);
      final outbox=OutboxWriter(db);
      final docs=DocumentRepositoryImpl(db:db,outbox:outbox);
      final expenses=ExpenseRepositoryImpl(db:db,outbox:outbox);
      Future<void> save(bool fail)=>db.transaction(()async{
        await store.consume(revision);
        final expense=await expenses.add(userId:'owner',vehicleId:'vehicle',draft:ExpenseDraft(category:draft.expenseCategory!,amount:double.parse(draft.cost!),incurredOn:DateTime(2025)));
        await docs.add(userId:'owner',vehicleId:'vehicle',draft:DocumentDraft(name:'Parking',category:DocumentCategory.receipt,localFilePath:file.path,links:[DocumentLink(kind:'expense',recordId:expense.id)]));
        if(fail)throw StateError('interrupted');
      });
      await expectLater(save(true),throwsStateError);
      expect(await store.read(),revision);
      expect(await db.select(db.outboxEntries).get(),isEmpty);
      await save(false);
      await expectLater(save(false),throwsStateError);
      expect(await store.read(),isNull);
      expect((await db.select(db.expenseRecords).getSingle()).amount,3000);
      expect(await db.select(db.outboxEntries).get(),hasLength(2));
      final doc=(await docs.watchForVehicle('vehicle').first).single;
      expect(await duplicateReceipt(file,null,[doc]),same(doc));
      final other=await File('${file.parent.path}/other.pdf').writeAsString('%PDF-tesX');
      expect(await duplicateReceipt(other,null,[doc]),isNull);
      await store.discard(await store.checkpoint(draft:draft,document:doc));
      expect(await file.exists(),isTrue);
    });
  });
  for(final locale in ['en','my']){
    testWidgets('narrow tab bar and editable fuel review in $locale',(tester)async{
      tester.view.physicalSize=const Size(320,640);tester.view.devicePixelRatio=1;
      addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
      final catalog=[FuelCatalogType(id:'d',userId:'owner',name:'Diesel',kind:FuelCatalogKind.liquid,unit:'L',createdAt:DateTime(2026),updatedAt:DateTime(2026))];
      final mileage = locale == 'en' ? ' km' : '';
      final draft=ReceiptParser().parse('Diesel\n20 L\nTotal 54300\nOdometer 12345$mileage',catalog:catalog);
      ReceiptDraft? reviewed;
      final dark=locale=='my';
      await tester.pumpWidget(MaterialApp(theme:ThemeData(brightness:dark?Brightness.dark:Brightness.light,extensions:[dark?DcoTokens.asciiGarageDark:DcoTokens.asciiGarageLight]),locale:Locale(locale),localizationsDelegates:AppLocalizations.localizationsDelegates,supportedLocales:AppLocalizations.supportedLocales,home:Scaffold(body:Column(children:[
        Expanded(child:ReceiptReview(draft:draft,catalog:catalog,canRefuel:true,onContinue:(d,choose){expect(choose,isFalse);reviewed=d;})),
        SizedBox(width:232,child:CustomFloatingNavBar(currentIndex:1,onTap:(_){},items:List.generate(4,(i)=>const CustomNavItem(label:'Maintenance',icon:Icons.car_repair)))),
      ]))));
      await tester.pumpAndSettle();
      final s=AppLocalizations.of(tester.element(find.byType(ReceiptReview)))!;
      expect(find.text(s.serviceDetailMileage), findsNothing);
      expect(find.text(s.receiptUnit), findsOneWidget);
      expect(find.text('L'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNothing);
      await tester.enterText(find.widgetWithText(TextField,'54300'),'57000');
      await tester.ensureVisible(find.text(s.receiptContinue));
      await tester.tap(find.text(s.receiptContinue));
      await tester.pumpAndSettle();
      expect(reviewed?.cost,'57000');
      expect(reviewed?.fuelTypeId,'d');
      expect(reviewed?.odometer, '12345');
      expect(reviewed?.odometerUnit, locale == 'en' ? 'km' : null);
      expect(tester.takeException(),isNull);
    });
  }
}
