import Foundation
import Combine

/// مخزن الحالة الرئيسي للتطبيق: يدير الرموز، المفضلة، البحث، والتخزين المحلي للرموز المخصصة
final class USSDStore: ObservableObject {
    @Published private(set) var customCodes: [USSDCode] = []
    @Published private(set) var favoriteIDs: Set<UUID> = []
    @Published var searchText: String = ""
    @Published var selectedCategory: USSDCategory? = nil

    private let customCodesKey = "ooredoo_ussd_custom_codes_v1"
    private let favoritesKey = "ooredoo_ussd_favorites_v1"

    init() {
        load()
    }

    /// جميع الرموز: الرسمية + المضافة من المستخدم
    var allCodes: [USSDCode] {
        customCodes + OoredooCodes.all
    }

    /// الرموز المفضلة فقط
    var favoriteCodes: [USSDCode] {
        allCodes.filter { favoriteIDs.contains($0.id) }
    }

    /// الرموز المصفاة حسب التصنيف ونص البحث
    var filteredCodes: [USSDCode] {
        let base = allCodes.filter { code in
            guard let selectedCategory else { return true }
            if selectedCategory == .custom {
                return code.isCustom
            }
            return code.category == selectedCategory
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return base }

        return base.filter { item in
            item.code.lowercased().contains(query)
                || item.title.lowercased().contains(query)
                || item.shortAction.lowercased().contains(query)
                || item.description.lowercased().contains(query)
                || item.category.rawValue.lowercased().contains(query)
                || item.tags.contains(where: { $0.lowercased().contains(query) })
        }
    }

    // MARK: - المفضلة

    func isFavorite(_ code: USSDCode) -> Bool {
        favoriteIDs.contains(code.id)
    }

    func toggleFavorite(_ code: USSDCode) {
        if favoriteIDs.contains(code.id) {
            favoriteIDs.remove(code.id)
        } else {
            favoriteIDs.insert(code.id)
        }
        saveFavorites()
    }

    // MARK: - إدارة الرموز المخصصة (CRUD)

    func addCustomCode(_ code: USSDCode) {
        var newCode = code
        newCode.isCustom = true
        newCode.isOfficial = false
        customCodes.insert(newCode, at: 0)
        saveCustomCodes()
    }

    func updateCustomCode(_ code: USSDCode) {
        guard let index = customCodes.firstIndex(where: { $0.id == code.id }) else { return }
        var updated = code
        updated.isCustom = true
        updated.isOfficial = false
        customCodes[index] = updated
        saveCustomCodes()
    }

    func deleteCustomCode(_ code: USSDCode) {
        customCodes.removeAll { $0.id == code.id }
        favoriteIDs.remove(code.id)
        saveCustomCodes()
        saveFavorites()
    }

    func deleteCustomCodes(at offsets: IndexSet) {
        let toDelete = offsets.map { customCodes[$0] }
        for code in toDelete {
            favoriteIDs.remove(code.id)
        }
        customCodes.remove(atOffsets: offsets)
        saveCustomCodes()
        saveFavorites()
    }

    func clearAllCustomData() {
        customCodes.removeAll()
        favoriteIDs.removeAll()
        saveCustomCodes()
        saveFavorites()
    }

    // MARK: - التخزين المحلي (UserDefaults)

    private func load() {
        if let data = UserDefaults.standard.data(forKey: customCodesKey),
           let decoded = try? JSONDecoder().decode([USSDCode].self, from: data) {
            customCodes = decoded
        }

        if let data = UserDefaults.standard.data(forKey: favoritesKey),
           let decoded = try? JSONDecoder().decode([UUID].self, from: data) {
            favoriteIDs = Set(decoded)
        }
    }

    private func saveCustomCodes() {
        if let encoded = try? JSONEncoder().encode(customCodes) {
            UserDefaults.standard.set(encoded, forKey: customCodesKey)
        }
    }

    private func saveFavorites() {
        if let encoded = try? JSONEncoder().encode(Array(favoriteIDs)) {
            UserDefaults.standard.set(encoded, forKey: favoritesKey)
        }
    }
}
