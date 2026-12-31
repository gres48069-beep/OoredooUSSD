import Foundation
import UIKit

/// أداة مساعدة لتشغيل رموز USSD أو الاتصال أو فتح الرسائل القصيرة مع ترميز الرمز # إلى %23 بشكل آمن على iOS
enum DialerHelper {
    enum LaunchResult {
        case opened
        case failed(String)
    }

    /// يبني رابط tel:// أو sms:// جاهز لنظام iOS
    static func buildURL(for rawCode: String, type: CodeActionType) -> URL? {
        let trimmed = rawCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        switch type {
        case .ussd, .call:
            // في iOS يجب ترميز الرمز # كـ %23 وإلا يتجاهل النظام بقية الرقم بعد #
            let encoded = trimmed
                .replacingOccurrences(of: " ", with: "")
                .replacingOccurrences(of: "#", with: "%23")
            return URL(string: "tel://\(encoded)")
        case .sms:
            let cleaned = trimmed.replacingOccurrences(of: " ", with: "")
            return URL(string: "sms:\(cleaned)")
        }
    }

    /// يفتح التطبيق المناسب على iPhone (الهاتف أو الرسائل)
    static func perform(_ rawCode: String, type: CodeActionType, completion: ((LaunchResult) -> Void)? = nil) {
        guard let url = buildURL(for: rawCode, type: type) else {
            completion?(.failed("صيغة الرمز غير صالحة للتشغيل."))
            return
        }

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        UIApplication.shared.open(url, options: [:]) { success in
            if success {
                completion?(.opened)
            } else {
                completion?(.failed("تعذر فتح تطبيق الهاتف أو الرسائل (قد يحدث هذا على المحاكي Simulator). يمكنك نسخ الرمز ولصقه يدوياً."))
            }
        }
    }

    /// نسخ الرمز إلى الحافظة مع اهتزاز خفيف لتأكيد النسخ
    static func copyToClipboard(_ text: String) {
        UIPasteboard.general.string = text
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
