import SwiftUI

struct AddEditCodeView: View {
    @Environment(\.presentationMode) private var presentationMode

    var existingCode: USSDCode?
    var onSave: (USSDCode) -> Void

    @State private var code: String = ""
    @State private var title: String = ""
    @State private var shortAction: String = ""
    @State private var description: String = ""
    @State private var feeNote: String = ""
    @State private var category: USSDCategory = .custom
    @State private var actionType: CodeActionType = .ussd

    private var isValid: Bool {
        !code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !shortAction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("الرمز والنوع")) {
                    TextField("مثال: *200# أو *151*1#", text: $code)
                        .keyboardType(.phonePad)
                        .environment(\.layoutDirection, .leftToRight)

                    Picker("نوع الإجراء", selection: $actionType) {
                        ForEach(CodeActionType.allCases) { type in
                            Text(type.label).tag(type)
                        }
                    }

                    Picker("التصنيف", selection: $category) {
                        ForEach(USSDCategory.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                }

                Section(header: Text("ما عمل هذا الرمز؟")) {
                    TextField("عنوان الرمز (مثلاً: باقة إنترنت يومية)", text: $title)
                    TextField("ملخص قصير للعمل", text: $shortAction)
                }

                Section(header: Text("الوصف التفصيلي")) {
                    TextEditor(text: $description)
                        .frame(minHeight: 100)
                }

                Section(header: Text("ملاحظات إضافية (اختياري)")) {
                    TextField("التكلفة (مثلاً: مجاني / 100 دج)", text: $feeNote)
                }
            }
            .navigationTitle(existingCode == nil ? "إضافة رمز جديد" : "تعديل الرمز")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("إلغاء") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("حفظ") {
                        save()
                    }
                    .font(.system(size: 17, weight: .bold, design: .default))
                    .disabled(!isValid)
                }
            }
            .onAppear {
                if let existing = existingCode {
                    code = existing.code
                    title = existing.title
                    shortAction = existing.shortAction
                    description = existing.description
                    feeNote = existing.feeNote ?? ""
                    category = existing.category
                    actionType = existing.actionType
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private func save() {
        let trimmedCode = code.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedAction = shortAction.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDesc = description.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedFee = feeNote.trimmingCharacters(in: .whitespacesAndNewlines)

        let result = USSDCode(
            id: existingCode?.id ?? UUID(),
            code: trimmedCode,
            title: trimmedTitle,
            shortAction: trimmedAction,
            description: trimmedDesc.isEmpty ? trimmedAction : trimmedDesc,
            category: category,
            actionType: actionType,
            feeNote: trimmedFee.isEmpty ? nil : trimmedFee,
            availability: existingCode?.availability,
            parameters: existingCode?.parameters ?? [],
            tags: [trimmedTitle, trimmedCode],
            isCustom: true,
            isOfficial: false
        )

        onSave(result)
        presentationMode.wrappedValue.dismiss()
    }
}
