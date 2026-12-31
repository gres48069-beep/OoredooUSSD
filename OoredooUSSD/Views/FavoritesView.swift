import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject private var store: USSDStore

    var body: some View {
        NavigationView {
            Group {
                if store.favoriteCodes.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "star.slash")
                            .font(.system(size: 46))
                            .foregroundColor(.secondary)
                        Text("قائمة المفضلة فارغة")
                            .font(.headline)
                        Text("اضغط على أيقونة النجمة بجانب أي رمز لحفظه هنا للوصول السريع.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 36)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemGroupedBackground))
                } else {
                    List {
                        ForEach(store.favoriteCodes) { item in
                            NavigationLink(destination: CodeDetailView(item: item)) {
                                CodeCardView(
                                    item: item,
                                    isFavorite: true,
                                    onCopy: { DialerHelper.copyToClipboard(item.code) },
                                    onToggleFavorite: { store.toggleFavorite(item) }
                                )
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("المفضلة")
        }
        .navigationViewStyle(.stack)
    }
}
