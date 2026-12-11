// ============================================================================
// Horizon Transactional Email Edge Function (Supabase / Deno)
//
// Endpoint: POST https://<project-ref>.supabase.co/functions/v1/send-email
// Required Supabase Secret: `RESEND_API_KEY` (and optional `FROM_EMAIL`).
//
// Supported templates:
//   - confirm_signup
//   - reset_password
//   - streak_milestone
//   - weekly_digest
//   - referral_invite
// ============================================================================

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

type TemplateKind =
  | "confirm_signup"
  | "reset_password"
  | "streak_milestone"
  | "weekly_digest"
  | "referral_invite";

interface EmailPayload {
  template: TemplateKind;
  to: string;
  data?: Record<string, string | number>;
}

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function renderShell(title: string, subtitle: string, bodyHtml: string, ctaLabel?: string, ctaUrl?: string): string {
  const ctaBlock = ctaLabel && ctaUrl
    ? `<div style="margin:28px 0 8px 0;text-align:center;">
         <a href="${escapeHtml(ctaUrl)}" style="display:inline-block;background:#FFFFFF;color:#081D69;font-weight:700;font-size:15px;text-decoration:none;padding:14px 28px;border-radius:999px;">
           ${escapeHtml(ctaLabel)}
         </a>
       </div>`
    : "";

  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1.0" />
  <title>${escapeHtml(title)}</title>
</head>
<body style="margin:0;padding:0;background-color:#020209;font-family:Inter,-apple-system,BlinkMacSystemFont,Segoe UI,Roboto,sans-serif;color:#FFFFFF;">
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background:linear-gradient(180deg,#081D69 0%,#060E2B 45%,#020209 100%);padding:36px 16px;">
    <tr>
      <td align="center">
        <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="max-width:520px;background-color:#0E1430;border:1px solid rgba(255,255,255,0.14);border-radius:24px;padding:32px 28px;">
          <tr>
            <td align="center" style="font-size:20px;font-weight:700;letter-spacing:-0.4px;color:#FFFFFF;padding-bottom:18px;">
              horizon
            </td>
          </tr>
          <tr>
            <td align="center" style="font-size:24px;font-weight:700;letter-spacing:-0.5px;color:#FFFFFF;padding-bottom:8px;">
              ${escapeHtml(title)}
            </td>
          </tr>
          <tr>
            <td align="center" style="font-size:14px;line-height:1.5;color:#C9D6F8;padding-bottom:22px;">
              ${escapeHtml(subtitle)}
            </td>
          </tr>
          <tr>
            <td style="font-size:14px;line-height:1.6;color:#C9D6F8;">
              ${bodyHtml}
              ${ctaBlock}
            </td>
          </tr>
          <tr>
            <td align="center" style="padding-top:26px;font-size:11px;color:#7D8AB8;border-top:1px solid rgba(255,255,255,0.1);">
              Horizon Breathwork · Sent because you have an active Horizon account.
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>`;
}

function buildEmail(payload: EmailPayload): { subject: string; html: string } {
  const d = payload.data ?? {};
  switch (payload.template) {
    case "confirm_signup": {
      const url = String(d.actionUrl ?? "https://wyuyhcuucslruazybahj.supabase.co");
      return {
        subject: "Confirm your Horizon account",
        html: renderShell(
          "Welcome to Horizon",
          "Confirm your email address to sync your lung calibration and breathing streaks across devices.",
          "<p>Tap below to verify your email and activate encrypted backup for your sessions.</p>",
          "Confirm Email",
          url,
        ),
      };
    }
    case "reset_password": {
      const url = String(d.actionUrl ?? "https://wyuyhcuucslruazybahj.supabase.co");
      return {
        subject: "Reset your Horizon password",
        html: renderShell(
          "Password Reset",
          "We received a request to reset your Horizon password.",
          "<p>If you didn't request this change, you can safely ignore this email.</p>",
          "Reset Password",
          url,
        ),
      };
    }
    case "streak_milestone": {
      const streak = escapeHtml(String(d.streakDays ?? "1"));
      return {
        subject: `${streak}-day breathing streak on Horizon`,
        html: renderShell(
          `${streak}-Day Streak`,
          "Consistency rewires your autonomic nervous system one breath at a time.",
          `<div style="background:#171B3D;border-radius:16px;padding:18px;text-align:center;">
             <div style="font-size:34px;font-weight:700;color:#F5A04A;">${streak} Days</div>
             <div style="font-size:12px;color:#C9D6F8;margin-top:4px;">Keep your daily 5-minute rhythm alive today.</div>
           </div>`,
        ),
      };
    }
    case "weekly_digest": {
      const minutes = escapeHtml(String(d.totalMinutes ?? "0"));
      const sessions = escapeHtml(String(d.totalSessions ?? "0"));
      const score = escapeHtml(String(d.lungScore ?? "—"));
      return {
        subject: "Your weekly Horizon breath summary",
        html: renderShell(
          "Your Week in Breath",
          "Here is a summary of your recorded breathing sessions.",
          `<table role="presentation" width="100%" cellspacing="8" cellpadding="0">
             <tr>
               <td style="background:#171B3D;border-radius:14px;padding:14px;text-align:center;">
                 <div style="font-size:22px;font-weight:700;color:#FFFFFF;">${sessions}</div>
                 <div style="font-size:11px;color:#7D8AB8;">SESSIONS</div>
               </td>
               <td style="background:#171B3D;border-radius:14px;padding:14px;text-align:center;">
                 <div style="font-size:22px;font-weight:700;color:#2BD2D6;">${minutes}m</div>
                 <div style="font-size:11px;color:#7D8AB8;">BREATHED</div>
               </td>
               <td style="background:#171B3D;border-radius:14px;padding:14px;text-align:center;">
                 <div style="font-size:22px;font-weight:700;color:#EF67AC;">${score}</div>
                 <div style="font-size:11px;color:#7D8AB8;">LUNG SCORE</div>
               </td>
             </tr>
           </table>`,
        ),
      };
    }
    case "referral_invite": {
      const code = escapeHtml(String(d.referralCode ?? ""));
      const inviter = escapeHtml(String(d.inviterName ?? "A friend"));
      return {
        subject: `${inviter} invited you to practice breathing on Horizon`,
        html: renderShell(
          "Breathe Better Together",
          `${inviter} invited you to try Horizon for guided breathwork and lung calibration.`,
          `<div style="background:#171B3D;border-radius:16px;padding:18px;text-align:center;">
             <div style="font-size:11px;color:#7D8AB8;letter-spacing:1px;">REFERRAL CODE</div>
             <div style="font-size:26px;font-weight:700;color:#90BDFF;margin-top:6px;">${code}</div>
           </div>`,
        ),
      };
    }
  }
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Missing Authorization header" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const client = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const { data: authData, error: authError } = await client.auth.getUser();
    if (authError || !authData?.user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const payload = (await req.json()) as EmailPayload;
    if (!payload.to || !payload.template) {
      return new Response(JSON.stringify({ error: "Invalid email payload" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { subject, html } = buildEmail(payload);
    const resendApiKey = Deno.env.get("RESEND_API_KEY");
    const fromEmail = Deno.env.get("FROM_EMAIL") ?? "Horizon <no-reply@horizonbreath.app>";

    if (!resendApiKey) {
      return new Response(
        JSON.stringify({
          queued: true,
          mode: "dry_run_no_resend_key",
          subject,
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const resp = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${resendApiKey}`,
      },
      body: JSON.stringify({
        from: fromEmail,
        to: [payload.to],
        subject,
        html,
      }),
    });

    const body = await resp.json();
    return new Response(JSON.stringify(body), {
      status: resp.status,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err) {
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
