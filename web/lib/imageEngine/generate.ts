// نقطه‌ی ورود موتور تولید تصویر (درون‌فرایندی).
// جایگزین فراخوانی شبکه‌ای Worker قبلی شده است: حالا تولید مستقیماً
// داخل همان سرور سایت انجام می‌شود (یک سرویس، بدون پرش شبکه‌ای و بدون رمز مشترک).
import { generateWithFallback } from "./providers/ProviderManager";
import type { GenerateRequest, GenerateResult } from "./types";

export type { GenerateRequest, GenerateResult, GeneratedImage, Quality } from "./types";

export async function generateImage(
  req: GenerateRequest,
): Promise<GenerateResult> {
  if (!req.productImageBase64 || !req.productMimeType) {
    throw new Error("عکس محصول الزامی است");
  }

  // پرامپت ساخته‌شده توسط موتور پرامپت پیشرفته (lib/promptEngine) اولویت دارد؛
  // در نبودش یک پرامپت پیش‌فرض ساده ساخته می‌شود تا تولید از کار نیفتد.
  const prompt =
    req.promptOverride?.trim() ||
    `Professional ${req.style} product photography. Keep the product's exact shape, color, texture and logos unchanged. Photorealistic, high quality, commercially usable.`;

  return generateWithFallback(req, prompt);
}
