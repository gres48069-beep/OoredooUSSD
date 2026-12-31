import SwiftUI

struct CustomCodesView: View {
    @EnvironmentObject private var store: USSDStore
    @State private var showingAddSheet = false

    var body: some View {
        NavigationView {
            Group {
                if store.customCodes.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "plus.square.dashed")
                            .font(.system(size: 46))
                            .foregroundColor(.secondary)
                        Text("لا توجد رموز مضافة يدوياً")
                            .font(.headline)
                        Text("يمكنك تسجيل أي رمز USSD جديد خاص بأوريدو مع شرح عمله ووصفه ليُحفظ على جهازك.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 36)
                        Button {
                            showingAddSheet = true
                        } label: {
                            Label("إضافة رمز جديد", systemImage: "plus")
                                .font(.system(size: 17, weight: .semibold, design: .default))
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color(red: 237 / 255, green: 28 / 255, blue: 36 / 255))
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemGroupedBackground))
                } else {
                    List {
                        ForEach(store.customCodes) { item in
                            NavigationLink(destination: CodeDetailView(item: item)) {
                                CodeCardView(
                                    item: item,
                                    isFavorite: store.isFavorite(item),
                                    onCopy: { DialerHelper.copyToClipboard(item.code) },
                                    onToggleFavorite: { store.toggleFavorite(item) }
                                )
                            }
                        }
                        .onDelete(perform: store.deleteCustomCodes)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("رموزي المضافة")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddEditCodeView { newCode in
                    store.addCustomCode(newCode)
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

