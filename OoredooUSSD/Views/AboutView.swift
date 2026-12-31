import SwiftUI

struct AboutView: View {
    @EnvironmentObject private var store: USSDStore
    @State private var showingResetConfirm = false

    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color(red: 237 / 255, green: 28 / 255, blue: 36 / 255))
                                .frame(width: 56, height: 56)
                            Text("USSD")
                                .font(.system(size: 12, weight: .heavy, design: .default))
                                .foregroundColor(.white)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("رموز أوريدو الجزائر")
                                .font(.headline)
                            Text("الإصدار 1.0.0 — متوافق مع iOS 15+")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section(header: Text("إحصائيات الدليل")) {
                    HStack {
                        Text("الرموز الأساسية")
                        Spacer()
                        Text("\(OoredooCodes.all.count)")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("رموزك المضافة")
                        Spacer()
                        Text("\(store.customCodes.count)")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("المفضلة")
                        Spacer()
                        Text("\(store.favoriteCodes.count)")
                            .foregroundColor(.secondary)
                    }
                }

                Section(header: Text("ملاحظة هامة حول العروض")) {
                    Text("قد تختلف بعض القوائم الفرعية أو توفر بعض الخدمات حسب نوع العرض الذي تستخدمه (دفع مسبق أو دفع بعدي). كما يمكن إدارة أغلب الاشتراكات وتتبع الاستهلاك في الوقت الفعلي عبر تطبيق My Ooredoo الرسمي.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                }

                Section(header: Text("ملاحظات مهمة حول iOS")) {
                    Text("• يعمل التطبيق بالكامل بدون الحاجة للاتصال بالإنترنت.\n• عند تشغيل رمز USSD على iPhone، يقوم نظام iOS بتحويلك إلى تطبيق الهاتف لعرض الرمز وتأكيد الاتصال يدوياً، وذلك لأن Apple تمنع الاتصال التلقائي المباشر برموز USSD حفاظاً على أمان المستخدم.\n• يتم ترميز الرمز # تلقائياً كـ %23 لضمان نقله بشكل صحيح إلى تطبيق الهاتف.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                }

                Section(header: Text("إخلاء مسؤولية")) {
                    Text("هذا التطبيق دليل مستقل لتنظيم وتسجيل رموز USSD الخاصة بشبكة Ooredoo الجزائر، وليس تطبيقاً رسمياً تابعاً لشركة أوريدو. قد تتغير بعض العروض أو الرموز مستقبلاً من قِبل المتعامل.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                }

                if !store.customCodes.isEmpty || !store.favoriteIDs.isEmpty {
                    Section {
                        Button(role: .destructive) {
                            showingResetConfirm = true
                        } label: {
                            Label("مسح الرموز المضافة والمفضلة", systemImage: "trash")
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("حول التطبيق")
            .alert("تأكيد المسح", isPresented: $showingResetConfirm) {
                Button("مسح الكل", role: .destructive) {
                    store.clearAllCustomData()
                }
                Button("إلغاء", role: .cancel) {}
            } message: {
                Text("سيتم حذف جميع الرموز التي أضفتها يدوياً وقائمة المفضلة. الرموز الأساسية ستبقى كما هي.")
            }
        }
        .navigationViewStyle(.stack)
    }
}
