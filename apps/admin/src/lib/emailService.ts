import { Resend } from 'resend';

interface SendOtpEmailParams {
  to: string;
  otp: string;
  studentName?: string;
  purpose?: string;
}

export class EmailService {
  private static resendClient: Resend | null = null;

  private static getResend(): Resend | null {
    if (this.resendClient) return this.resendClient;
    const apiKey = process.env.RESEND_API_KEY;
    if (apiKey && apiKey.trim().length > 0) {
      this.resendClient = new Resend(apiKey);
      return this.resendClient;
    }
    return null;
  }

  /**
   * Dispatches a 6-digit OTP verification email to the student scholar.
   */
  static async sendOtpEmail({
    to,
    otp,
    studentName = 'Student Scholar',
    purpose = 'account verification',
  }: SendOtpEmailParams): Promise<{ success: boolean; messageId?: string; simulated?: boolean }> {
    const normalizedTo = to.toLowerCase().trim();
    const resend = this.getResend();

    const emailSubject = `Syncra Security Code: ${otp}`;
    const emailHtml = `
      <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 24px; background-color: #F7FAF4; border-radius: 20px; border: 1px solid #D3E7B7;">
        <div style="text-align: center; margin-bottom: 24px;">
          <div style="display: inline-block; background-color: #8EB665; color: #151C16; font-size: 22px; font-weight: 800; padding: 10px 24px; border-radius: 14px; letter-spacing: 0.5px;">
            SYNCRA
          </div>
          <p style="color: #5A6652; font-size: 13px; margin-top: 8px;">Academic Momentum & Study Habit OS</p>
        </div>

        <div style="background-color: #FFFFFF; padding: 32px; border-radius: 16px; border: 1px solid #E8F2D8; box-shadow: 0 4px 12px rgba(0,0,0,0.03);">
          <h2 style="color: #1B1D1E; font-size: 20px; font-weight: 700; margin-top: 0;">Hello ${studentName},</h2>
          <p style="color: #5A6652; font-size: 14px; line-height: 1.6;">
            Use the following 6-digit verification code to complete your ${purpose} on Project Syncra:
          </p>

          <div style="text-align: center; margin: 28px 0;">
            <div style="display: inline-block; background-color: #E8F2D8; color: #1B1D1E; font-size: 32px; font-weight: 800; letter-spacing: 8px; padding: 14px 28px; border-radius: 12px; border: 2px solid #8EB665;">
              ${otp}
            </div>
          </div>

          <p style="color: #8B9984; font-size: 12px; line-height: 1.5; margin-bottom: 0;">
            This security code will expire in <strong>10 minutes</strong>. If you did not request this code, you can safely ignore this email.
          </p>
        </div>

        <div style="text-align: center; margin-top: 24px; color: #8B9984; font-size: 11px;">
          &copy; ${new Date().getFullYear()} Project Syncra. All rights reserved.
        </div>
      </div>
    `;

    // 1. If Resend API Key is available, dispatch via Resend
    if (resend) {
      try {
        const fromEmail = process.env.EMAIL_FROM || 'Syncra <auth@syncra.edu>';
        const data = await resend.emails.send({
          from: fromEmail,
          to: [normalizedTo],
          subject: emailSubject,
          html: emailHtml,
        });

        console.log(`[EMAIL_DISPATCH] Real email sent to ${normalizedTo} via Resend. ID: ${data.data?.id}`);
        return { success: true, messageId: data.data?.id };
      } catch (err: any) {
        console.error(`[EMAIL_DISPATCH_WARN] Resend delivery failed:`, err.message);
      }
    }

    // 2. Fallback logger for sandbox / zero-cost environments
    console.log(`[EMAIL_DISPATCH_SIMULATED]`);
    console.log(`  To: ${normalizedTo}`);
    console.log(`  Subject: ${emailSubject}`);
    console.log(`  OTP: ${otp}`);
    console.log(`  Purpose: ${purpose}`);

    return { success: true, simulated: true };
  }
}
