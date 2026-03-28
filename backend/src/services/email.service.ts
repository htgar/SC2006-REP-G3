import { config } from '../config';

export class EmailService {
  private get sender(): string {
    return `${config.resendFromName} <${config.resendFromEmail}>`;
  }

  async sendOtpEmail(to: string, otpCode: string, expiresInMinutes: number): Promise<void> {
    const subject = 'Your GoJio verification code';
    const text = `Your GoJio login verification code is ${otpCode}. It expires in ${expiresInMinutes} minutes.`;
    const html = `
      <div style="font-family:Segoe UI,Arial,sans-serif;line-height:1.5;color:#1f2937;max-width:520px;margin:0 auto;padding:20px">
        <h2 style="margin:0 0 12px;color:#4450df">Verify your GoJio sign in</h2>
        <p style="margin:0 0 12px">Use the one-time code below to complete your login:</p>
        <div style="font-size:30px;font-weight:700;letter-spacing:6px;background:#eef2ff;color:#1e3a8a;border:1px solid #c7d2fe;border-radius:10px;padding:12px 16px;display:inline-block">${otpCode}</div>
        <p style="margin:12px 0 0">This code expires in ${expiresInMinutes} minutes.</p>
        <p style="margin:10px 0 0;color:#6b7280;font-size:13px">If you did not request this, you can ignore this email.</p>
      </div>
    `;

    if (!config.resendApiKey) {
      console.log(`[Auth OTP] Resend not configured. To: ${to} | OTP: ${otpCode}`);
      return;
    }

    let attempt = 0;
    let lastError: string | null = null;
    const maxAttempts = Math.max(1, config.resendMaxRetries + 1);

    while (attempt < maxAttempts) {
      attempt += 1;
      const controller = new AbortController();
      const timeout = setTimeout(() => controller.abort(), config.resendTimeoutMs);

      try {
        const response = await fetch('https://api.resend.com/emails', {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${config.resendApiKey}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            from: this.sender,
            to,
            subject,
            text,
            html,
          }),
          signal: controller.signal,
        });

        clearTimeout(timeout);

        if (response.ok) {
          return;
        }

        const details = await response.text();
        lastError = `Resend email failed (${response.status}): ${details}`;
      } catch (err: any) {
        clearTimeout(timeout);
        lastError = err?.name === 'AbortError'
          ? `Resend email timeout after ${config.resendTimeoutMs}ms`
          : `Resend email error: ${err?.message || 'unknown error'}`;
      }

      if (attempt < maxAttempts) {
        await this.sleep(250 * attempt);
      }
    }

    console.warn(`[Auth OTP] Email delivery failed (non-fatal): ${lastError}`);
    console.log(`[Auth OTP] DEV fallback — To: ${to} | OTP: ${otpCode}`);
  }

  private sleep(ms: number): Promise<void> {
    return new Promise((resolve) => setTimeout(resolve, ms));
  }
}

export const emailService = new EmailService();
