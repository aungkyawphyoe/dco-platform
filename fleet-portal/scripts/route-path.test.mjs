import test from "node:test";
import assert from "node:assert/strict";
import { parsePath, projectPath, splitPath } from "../src/lib/route-path.ts";

const stops = [{ id: "a" }, { id: "b" }];
const legs = { a: "16,96", b: "16.5,96.7\n17,97" };

test("the same stops preserve different bends and round-trip without reordering", () => {
  const { path } = parsePath(stops, legs);
  assert.deepEqual(path, [{ lat:16, lng:96, stop_id:"a" }, { lat:16.5, lng:96.7 }, { lat:17, lng:97, stop_id:"b" }]);
  assert.deepEqual(parsePath(stops, splitPath(path)).path, path);
  const other = parsePath(stops, { ...legs, b: "16.5,96.2\n17,97" }).path;
  assert.notDeepEqual(projectPath(path), projectPath(other));
  assert.deepEqual(parsePath([...stops].reverse(), legs).path.map(p => p.stop_id), [undefined,"b","a"]);
});

test("drafts, missing stops, repeated points and malformed coordinates", () => {
  assert.deepEqual(parsePath(stops, {}), {});
  assert.equal(parsePath(stops, { a: "1,2" }).error, "missingLeg");
  assert.equal(parsePath(stops, { ...legs, b: "16,96" }).error, "repeatPoint");
  assert.equal(parsePath([stops[0]], legs).error, "shortPath");
  for (const row of ["0,", "a,0", "1,2,3", "91,50", "0,181", "NaN,NaN"]) {
    assert.deepEqual(parsePath(stops, { ...legs, b: "16.5,96.7\n" + row }), { error:"invalidCoordinate", stop:2, line:2 });
  }
});

test("a dateline crossing projects eastward without stretching across the world", () => {
  const [a,b] = projectPath([{lat:1,lng:179},{lat:1,lng:-179}]);
  assert.ok(a.x < b.x);
  assert.equal(a.y,b.y);
});
