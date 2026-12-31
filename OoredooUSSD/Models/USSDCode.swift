import Foundation
import SwiftUI

/// نوع الرمز: USSD تفاعلي، اتصال مباشر، أو رسالة قصيرة SMS
enum CodeActionType: String, Codable, CaseIterable, Identifiable {
    case ussd
    case call
    case sms

    var id: String { rawValue }

    var label: String {
        switch self {
        case .ussd: return "USSD"
        case .call: return "اتصال"
        case .sms: return "SMS"
        }
    }

    var systemImage: String {
        switch self {
        case .ussd: return "number.square.fill"
        case .call: return "phone.fill"
        case .sms: return "message.fill"
        }
    }

    var actionTitle: String {
        switch self {
        case .ussd: return "تشغيل الرمز"
        case .call: return "اتصال مباشر"
        case .sms: return "فتح الرسائل"
        }
    }
}

/// تصنيفات رموز أوريدو الجزائر (مطابقة لأقسام الدليل)
enum USSDCategory: String, Codable, CaseIterable, Identifiable {
    case accountAndOffers = "الحساب والرصيد والعروض"
    case transferAndServices = "التحويل والخدمات الإضافية"
    case supportAndNumbers = "أرقام الخدمات والزبائن"
    case custom = "رموزي المضافة"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .accountAndOffers: return "creditcard.fill"
        case .transferAndServices: return "arrow.left.arrow.right.circle.fill"
        case .supportAndNumbers: return "phone.badge.checkmark"
        case .custom: return "plus.circle.fill"
        }
    }

    var tintColor: Color {
        switch self {
        case .accountAndOffers: return .red
        case .transferAndServices: return .orange
        case .supportAndNumbers: return .green
        case .custom: return .teal
        }
    }
}

/// حقل متغير للرموز التي تحتوي على قيم يدخلها المستخدم (مثل رمز بطاقة التعبئة أو الرقم والمبلغ)
struct USSDParameter: Codable, Hashable, Identifiable {
    var id: String { placeholder }
    let placeholder: String     // مثال: "{CODE}"
    let title: String           // مثال: "رمز بطاقة التعبئة"
    let hint: String            // مثال: "أدخل أرقام البطاقة الموجودة خلف الخدش"
    let isNumeric: Bool
}

/// نموذج بيانات رمز USSD أو خدمة هاتفية
struct USSDCode: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var code: String                        // الرمز مثل *200#
    var title: String                       // اسم الخدمة / ما عمل هذا الرمز
    var shortAction: String                 // جملة قصيرة توضح الوظيفة الرئيسية
    var description: String                 // وصف تفصيلي للرمز وطريقة استخدامه
    var category: USSDCategory
    var actionType: CodeActionType = .ussd
    var feeNote: String? = nil              // ملاحظة التكلفة إن وجدت (مثلاً: مجاني / 10 دج)
    var availability: String? = nil         // العروض المؤهلة إن وجدت
    var parameters: [USSDParameter] = []    // الحقول المطلوبة لبناء الرمز
    var tags: [String] = []                 // كلمات مفتاحية للبحث السريع
    var isCustom: Bool = false              // هل أضافه المستخدم بنفسه؟
    var isOfficial: Bool = true             // هل هو موثق من موقع أوريدو الرسمي؟

    /// يبني الرمز النهائي بعد تعويض المتغيرات المدخلة من المستخدم
    func formattedCode(with values: [String: String]) -> String {
        var result = code
        for param in parameters {
            let cleaned = (values[param.placeholder] ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !cleaned.isEmpty {
                result = result.replacingOccurrences(of: param.placeholder, with: cleaned)
            }
        }
        return result
    }

    /// يتحقق مما إذا كانت جميع المتغيرات قد تم إدخالها
    func isReadyToDial(with values: [String: String]) -> Bool {
        for param in parameters {
            let value = (values[param.placeholder] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if value.isEmpty { return false }
        }
        return true
    }

    /// النص المعروض للرمز مع استبدال القوالب بعناوين عربية واضحة
    var displayCode: String {
        var result = code
        for param in parameters {
            result = result.replacingOccurrences(of: param.placeholder, with: param.title)
        }
        return result
    }
}
