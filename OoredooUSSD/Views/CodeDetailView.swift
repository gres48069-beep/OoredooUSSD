import SwiftUI

struct CodeDetailView: View {
    @EnvironmentObject private var store: USSDStore
    @Environment(\.presentationMode) private var presentationMode

    let item: USSDCode

    @State private var paramValues: [String: String] = [:]
    @State private var showingShare = false
    @State private var showingEdit = false
    @State private var showingDeleteConfirm = false
    @State private var alertMessage: String?
    @State private var copiedFeedback = false

    private var activeCode: String {
        item.formattedCode(with: paramValues)
    }

    private var canRunAction: Bool {
        item.isReadyToDial(with: paramValues)
    }

    private var shareText: String {
        """
        \(item.title) — أوريدو الجزائر
        الرمز: \(activeCode)
        العمل: \(item.shortAction)
        الوصف: \(item.description)
        """
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // بطاقة الرمز الرئيسية
                VStack(spacing: 12) {
                    Label(item.category.rawValue, systemImage: item.category.icon)
                        .font(.system(size: 12, weight: .semibold, design: .default))
                        .foregroundColor(item.category.tintColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(item.category.tintColor.opacity(0.14))
                        .cornerRadius(12)

                    Text(canRunAction ? activeCode : item.displayCode)
                        .font(.system(size: 28, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(red: 237 / 255, green: 28 / 255, blue: 36 / 255))
                        .multilineTextAlignment(.center)
                        .environment(\.layoutDirection, .leftToRight)
                        .padding(.horizontal, 8)

                    Text(item.title)
                        .font(.system(size: 20, weight: .bold, design: .default))
                        .multilineTextAlignment(.center)

                    HStack(spacing: 8) {
                        Label(item.actionType.label, systemImage: item.actionType.systemImage)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        if item.isOfficial {
                            Text("• موثق من أوريدو")
                                .font(.caption)
                                .foregroundColor(.green)
                        } else if item.isCustom {
                            Text("• رمز مضاف يدوياً")
                                .font(.caption)
                                .foregroundColor(.teal)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(20)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(16)

                // حقول إدخال البيانات للرموز الديناميكية (مثل *222*CODE# و *115*PHONE*AMOUNT#)
                if !item.parameters.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("أدخل البيانات لتكوين الرمز", systemImage: "square.and.pencil")
                            .font(.headline)

                        ForEach(item.parameters) { param in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(param.title)
                                    .font(.system(size: 15, weight: .semibold, design: .default))

                                TextField(param.hint, text: binding(for: param.placeholder))
                                    .keyboardType(param.isNumeric ? .numberPad : .default)
                                    .padding(12)
                                    .background(Color(.tertiarySystemGroupedBackground))
                                    .cornerRadius(10)
                                    .environment(\.layoutDirection, .leftToRight)
                            }
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(16)
                }

                // أزرار الإجراءات: تشغيل + نسخ + مشاركة
                VStack(spacing: 10) {
                    Button {
                        DialerHelper.perform(activeCode, type: item.actionType) { result in
                            if case .failed(let message) = result {
                                alertMessage = message
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: item.actionType.systemImage)
                            Text(item.actionType.actionTitle)
                                .font(.system(size: 17, weight: .bold, design: .default))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            canRunAction
                                ? Color(red: 237 / 255, green: 28 / 255, blue: 36 / 255)
                                : Color.gray.opacity(0.45)
                        )
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(!canRunAction)

                    HStack(spacing: 10) {
                        Button {
                            DialerHelper.copyToClipboard(activeCode)
                            withAnimation {
                                copiedFeedback = true
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                                withAnimation {
                                    copiedFeedback = false
                                }
                            }
                        } label: {
                            HStack {
                                Image(systemName: copiedFeedback ? "checkmark.circle.fill" : "doc.on.doc")
                                Text(copiedFeedback ? "تم النسخ" : "نسخ الرمز")
                                    .font(.system(size: 17, weight: .semibold, design: .default))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .foregroundColor(copiedFeedback ? .green : .primary)
                            .cornerRadius(12)
                        }

                        Button {
                            showingShare = true
                        } label: {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("مشاركة")
                                    .font(.system(size: 17, weight: .semibold, design: .default))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .foregroundColor(.primary)
                            .cornerRadius(12)
                        }
                    }
                }

                // قسم: ما عمل هذا الرمز والوصف
                VStack(alignment: .leading, spacing: 14) {
                    detailSection(title: "ما عمل هذا الرمز؟", icon: "bolt.circle.fill", color: .orange, content: item.shortAction)
                    Divider()
                    detailSection(title: "الوصف التفصيلي", icon: "text.alignright", color: .blue, content: item.description)

                    if let fee = item.feeNote, !fee.isEmpty {
                        Divider()
                        detailSection(title: "التكلفة", icon: "banknote.fill", color: .green, content: fee)
                    }

                    if let availability = item.availability, !availability.isEmpty {
                        Divider()
                        detailSection(title: "العروض المتاحة", icon: "simcard.fill", color: .purple, content: availability)
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(16)

                // ملاحظة مهمة حول نظام iOS
                if item.actionType == .ussd {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.blue)
                        Text("ملاحظة لمستخدمي iPhone: يقوم نظام iOS بتحويلك إلى تطبيق الهاتف لعرض الرمز وتأكيد الاتصال يدوياً لأسباب أمنية.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    .padding(12)
                    .background(Color.blue.opacity(0.08))
                    .cornerRadius(12)
                }

                // خيارات التعديل والحذف للرموز المخصصة فقط
                if item.isCustom {
                    HStack(spacing: 12) {
                        Button {
                            showingEdit = true
                        } label: {
                            Label("تعديل الرمز", systemImage: "pencil")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.teal.opacity(0.14))
                                .foregroundColor(.teal)
                                .cornerRadius(12)
                        }

                        Button {
                            showingDeleteConfirm = true
                        } label: {
                            Label("حذف", systemImage: "trash")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.red.opacity(0.14))
                                .foregroundColor(.red)
                                .cornerRadius(12)
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("تفاصيل الرمز")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    store.toggleFavorite(item)
                } label: {
                    Image(systemName: store.isFavorite(item) ? "star.fill" : "star")
                        .foregroundColor(store.isFavorite(item) ? .yellow : .secondary)
                }
            }
        }
        .sheet(isPresented: $showingShare) {
            ShareSheet(items: [shareText])
        }
        .sheet(isPresented: $showingEdit) {
            AddEditCodeView(existingCode: item) { updated in
                store.updateCustomCode(updated)
            }
        }
        .alert("تنبيه", isPresented: Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )) {
            Button("حسناً", role: .cancel) {}
        } message: {
            Text(alertMessage ?? "")
        }
        .alert("حذف الرمز", isPresented: $showingDeleteConfirm) {
            Button("حذف", role: .destructive) {
                store.deleteCustomCode(item)
                presentationMode.wrappedValue.dismiss()
            }
            Button("إلغاء", role: .cancel) {}
        } message: {
            Text("هل أنت متأكد من حذف هذا الرمز من قائمتك؟")
        }
    }

    private func binding(for key: String) -> Binding<String> {
        Binding(
            get: { paramValues[key] ?? "" },
            set: { paramValues[key] = $0 }
        )
    }

    private func detailSection(title: String, icon: String, color: Color, content: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.system(size: 15, weight: .bold, design: .default))
                .foregroundColor(color)
            Text(content)
                .font(.body)
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

