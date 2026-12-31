import SwiftUI

struct CodeListView: View {
    @EnvironmentObject private var store: USSDStore
    @State private var showingAddSheet = false
    @State private var toastMessage: String?

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // شريط التصنيفات الأفقي
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        categoryChip(title: "الكل", icon: "square.grid.2x2.fill", isSelected: store.selectedCategory == nil) {
                            store.selectedCategory = nil
                        }

                        ForEach(USSDCategory.allCases) { category in
                            categoryChip(
                                title: category.rawValue,
                                icon: category.icon,
                                isSelected: store.selectedCategory == category
                            ) {
                                store.selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(Color(.systemBackground))

                Divider()

                // قائمة الرموز
                if store.filteredCodes.isEmpty {
                    emptyStateView
                } else {
                    List {
                        Section {
                            ForEach(store.filteredCodes) { item in
                                NavigationLink(destination: CodeDetailView(item: item)) {
                                    CodeCardView(
                                        item: item,
                                        isFavorite: store.isFavorite(item),
                                        onCopy: {
                                            DialerHelper.copyToClipboard(item.code)
                                            showToast("تم نسخ \(item.code)")
                                        },
                                        onToggleFavorite: {
                                            store.toggleFavorite(item)
                                        }
                                    )
                                }
                            }
                        } header: {
                            Text("عدد الرموز: \(store.filteredCodes.count)")
                                .font(.caption)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("رموز أوريدو الجزائر")
            .searchable(
                text: $store.searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "ابحث برقم الرمز أو عمله..."
            )
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityLabel("إضافة رمز جديد")
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddEditCodeView { newCode in
                    store.addCustomCode(newCode)
                    showToast("تم حفظ الرمز بنجاح")
                }
            }
            .overlay(alignment: .bottom) {
                if let message = toastMessage {
                    Text(message)
                        .font(.system(size: 15, weight: .medium, design: .default))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.black.opacity(0.85))
                        .cornerRadius(20)
                        .padding(.bottom, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private func categoryChip(title: String, icon: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.system(size: 12, weight: .semibold, design: .default))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                isSelected
                    ? Color(red: 237 / 255, green: 28 / 255, blue: 36 / 255)
                    : Color(.secondarySystemFill)
            )
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(18)
        }
        .buttonStyle(.plain)
    }

    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 44))
                .foregroundColor(.secondary)
            Text("لا توجد رموز مطابقة")
                .font(.headline)
            Text("جرّب البحث بكلمة أخرى أو أضف الرمز بنفسك من زر (+).")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }

    private func showToast(_ text: String) {
        withAnimation(.easeInOut(duration: 0.2)) {
            toastMessage = text
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeInOut(duration: 0.25)) {
                if toastMessage == text {
                    toastMessage = nil
                }
            }
        }
    }
}
