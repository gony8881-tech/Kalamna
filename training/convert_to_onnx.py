"""سكربت تحويل نموذج الترجمة من Hugging Face إلى صيغة ONNX للعمل محلياً على الهاتف."""

import argparse
import os
import onnx
import torch
import transformers
from transformers import AutoModelForSeq2SeqLM, AutoTokenizer


# غلاف خفيف للنموذج يثبّت المدخلات والمخرجات المطلوبة لتصدير ONNX بشكل سليم
class Seq2SeqOnnxWrapper(torch.nn.Module):
    """تغليف نموذج Seq2Seq لإرجاع احتمالات التوكنات (logits) أثناء التصدير."""

    def __init__(self, model: torch.nn.Module) -> None:
        super().__init__()
        self.model = model

    def forward(
        self,
        input_ids: torch.Tensor,
        attention_mask: torch.Tensor,
        decoder_input_ids: torch.Tensor,
    ) -> torch.Tensor:
        # تعطيل use_cache أثناء التصدير الثابت لضمان توافق الرسم البياني في ONNX
        outputs = self.model(
            input_ids=input_ids,
            attention_mask=attention_mask,
            decoder_input_ids=decoder_input_ids,
            use_cache=False,
        )
        return outputs.logits


def export_translation_model_to_onnx(
    model_name: str = "Helsinki-NLP/opus-mt-ar-en",
    output_dir: str = os.path.join("training", "onnx_models", "ar_to_en"),
    opset_version: int = 14,
) -> str:
    """تحميل نموذج الترجمة والمحلل اللغوي ثم تصدير النموذج إلى صيغة ONNX."""
    # 1. إنشاء مجلد الحفظ إذا لم يكن موجوداً مسبقاً
    os.makedirs(output_dir, exist_ok=True)
    onnx_output_path = os.path.join(output_dir, "model.onnx")

    # 2. تحميل المحلل اللغوي (Tokenizer) والنموذج من Hugging Face
    print(f"جاري تحميل المحلل اللغوي والنموذج: {model_name} ...")
    tokenizer = AutoTokenizer.from_pretrained(model_name)
    model = AutoModelForSeq2SeqLM.from_pretrained(model_name)
    model.eval()

    # حفظ ملفات المحلل اللغوي بجانب ملف ONNX لاستخدامها لاحقاً داخل التطبيق
    tokenizer.save_pretrained(output_dir)

    # 3. تجهيز مدخلات وهمية (Dummy Input) باستخدام المحلل اللغوي لتتبع أبعاد النموذج
    sample_text = "مرحبا كيف حالك اليوم"
    encoded_inputs = tokenizer(sample_text, return_tensors="pt")
    input_ids = encoded_inputs["input_ids"]
    attention_mask = encoded_inputs["attention_mask"]

    # تجهيز مدخل البداية للمفكك (Decoder) بالاعتماد على رمز البداية في إعدادات النموذج
    decoder_start_token_id = model.config.decoder_start_token_id
    if decoder_start_token_id is None:
        decoder_start_token_id = model.config.pad_token_id or 0
    decoder_input_ids = torch.tensor(
        [[decoder_start_token_id]],
        dtype=torch.long,
    )

    # 4. تغليف النموذج وتحديد المحاور الديناميكية لدعم نصوص بأطوال مختلفة
    wrapped_model = Seq2SeqOnnxWrapper(model)
    wrapped_model.eval()

    dynamic_axes = {
        "input_ids": {0: "batch_size", 1: "sequence_length"},
        "attention_mask": {0: "batch_size", 1: "sequence_length"},
        "decoder_input_ids": {0: "batch_size", 1: "decoder_sequence_length"},
        "logits": {0: "batch_size", 1: "decoder_sequence_length"},
    }

    # 5. تصدير النموذج إلى صيغة ONNX عبر torch.onnx.export
    print(f"جاري تصدير النموذج إلى ONNX في المسار: {onnx_output_path} ...")
    with torch.no_grad():
        torch.onnx.export(
            wrapped_model,
            (input_ids, attention_mask, decoder_input_ids),
            onnx_output_path,
            input_names=["input_ids", "attention_mask", "decoder_input_ids"],
            output_names=["logits"],
            dynamic_axes=dynamic_axes,
            opset_version=opset_version,
            do_constant_folding=True,
        )

    # 6. التحقق من سلامة ملف ONNX الناتج باستخدام مكتبة onnx
    onnx_model = onnx.load(onnx_output_path)
    onnx.checker.check_model(onnx_model)
    print(
        f"تم التحويل بنجاح (transformers {transformers.__version__}) -> "
        f"{onnx_output_path}"
    )
    return onnx_output_path


def parse_args() -> argparse.Namespace:
    """قراءة خيارات سطر الأوامر للسكربت."""
    parser = argparse.ArgumentParser(
        description="تحويل نموذج ترجمة من Hugging Face إلى صيغة ONNX.",
    )
    parser.add_argument(
        "--model",
        default="Helsinki-NLP/opus-mt-ar-en",
        help="معرّف النموذج في Hugging Face (الافتراضي: Helsinki-NLP/opus-mt-ar-en).",
    )
    parser.add_argument(
        "--output",
        default=os.path.join("training", "onnx_models", "ar_to_en"),
        help="مجلد حفظ ملفات ONNX والمحلل اللغوي.",
    )
    parser.add_argument(
        "--opset",
        type=int,
        default=14,
        help="رقم إصدار ONNX opset المستخدم في التصدير (الافتراضي: 14).",
    )
    return parser.parse_args()


if __name__ == "__main__":
    args = parse_args()
    export_translation_model_to_onnx(
        model_name=args.model,
        output_dir=args.output,
        opset_version=args.opset,
    )
