import SwiftData
import SwiftUI

struct EntryEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let entry: CoffeeEntry?
    @State private var beanName: String
    @State private var countryID: String
    @State private var consumedAt: Date
    @State private var roast: RoastLevel
    @State private var storeName: String
    @State private var errorMessage: String?

    init(entry: CoffeeEntry? = nil) {
        self.entry = entry
        _beanName = State(initialValue: entry?.beanName ?? "")
        _countryID = State(initialValue: entry?.countryID ?? CountryCatalog.all[0].id)
        _consumedAt = State(initialValue: entry?.consumedAt ?? .now)
        _roast = State(initialValue: entry?.roast ?? .medium)
        _storeName = State(initialValue: entry?.storeName ?? "")
    }

    private var canSave: Bool {
        !beanName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("entry.section.coffee") {
                    TextField("entry.bean_name", text: $beanName)
                    Picker("entry.country", selection: $countryID) {
                        ForEach(CountryCatalog.all) { country in
                            Text(country.name).tag(country.id)
                        }
                    }
                    Picker("entry.roast", selection: $roast) {
                        ForEach(RoastLevel.allCases) { level in
                            Text(level.localizedName).tag(level)
                        }
                    }
                }

                Section("entry.section.visit") {
                    DatePicker("entry.date", selection: $consumedAt, displayedComponents: .date)
                    TextField("entry.store_optional", text: $storeName)
                }
            }
            .navigationTitle(LocalizedStringKey(entry == nil ? "entry.new_title" : "entry.edit_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("action.cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("action.save") {
                        save()
                    }
                    .disabled(!canSave)
                }
            }
            .alert("error.title", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("action.ok") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func save() {
        let cleanBeanName = beanName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanStoreName = storeName.trimmingCharacters(in: .whitespacesAndNewlines)

        if let entry {
            entry.beanName = cleanBeanName
            entry.countryID = countryID
            entry.consumedAt = consumedAt
            entry.roast = roast
            entry.storeName = cleanStoreName
            entry.updatedAt = .now
        } else {
            modelContext.insert(
                CoffeeEntry(
                    beanName: cleanBeanName,
                    countryID: countryID,
                    consumedAt: consumedAt,
                    roast: roast,
                    storeName: cleanStoreName
                )
            )
        }

        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            errorMessage = error.localizedDescription
        }
    }
}
