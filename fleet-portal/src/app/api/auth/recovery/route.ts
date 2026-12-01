import { NextRequest, NextResponse } from "next/server";
import { z } from "zod";
import { upstream } from "@/lib/api/upstream";
import { authBackoffResponse } from "@/lib/auth/backoff-response";
import { clearSessionCookies } from "@/lib/auth/cookies";
import { rejectCrossOrigin } from "@/lib/auth/request-origin";

const bodySchema = z.discriminatedUnion("step", [
  z.object({ step: z.literal("request"), email: z.email().max(254) }),
  z.object({
    step: z.literal("confirm"),
    challenge_id: z.uuid(),
    code: z.string().regex(/^\d{6}$/),
    password: z.string().min(8).max(128),
  }),
]);

function error(status: number, code: string, message: string) {
  return NextResponse.json({ error: { code, message } }, { status });
}

export async function POST(request: NextRequest) {
  const rejected = rejectCrossOrigin(request);
  if (rejected) return rejected;

  const parsed = bodySchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) return error(422, "validation", "Check the details you entered and try again.");

  const { step, ...body } = parsed.data;
  const path = step === "request" ? "/auth/recovery-code" : "/auth/recovery-code/confirm";
  const response = await upstream(path, { method: "POST", body: JSON.stringify(body) }).catch(() => null);
  if (!response) return error(502, "recovery_unavailable", "Password recovery is unavailable. Try again shortly.");

  const backoff = authBackoffResponse(response);
  if (backoff) return backoff;

  if (step === "request" && response.status === 200) {
    return new NextResponse(response.body, { headers: { "Content-Type": "application/json" } });
  }
  if (step === "confirm" && response.status === 204) {
    const result = new NextResponse(null, { status: 204 });
    clearSessionCookies(result);
    return result;
  }
  if (step === "confirm" && response.status === 400) {
    return error(400, "invalid_code", "That code is incorrect, expired, or already used. Check it or request a new code.");
  }
  return error(502, "recovery_unavailable", "Password recovery is unavailable. Try again shortly.");
}
