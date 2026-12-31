import SwiftUI
import UIKit

/// غلاف لـ UIActivityViewController لتوفير المشاركة على iOS 15+ (بديل ShareLink المتاح من iOS 16)
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
