import Foundation

// Un gestore singleton per caricare e salvare i record delle sessioni
class StatisticsStore {
    static let shared = StatisticsStore()
    private let key = "sessionRecords" // La chiave per UserDefaults

    // Carica tutti i record salvati
    func loadRecords() -> [SessionRecord] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        
        do {
            let records = try JSONDecoder().decode([SessionRecord].self, from: data)
            return records
        } catch {
            print("Failed to decode session records: \(error)")
            return []
        }
    }
    
    // --- NUOVA FUNZIONE ---
        // Salva un array completo di record (usato per l'eliminazione)
        func replaceRecords(with newRecords: [SessionRecord]) {
            saveRecords(newRecords) // Chiama la funzione privata esistente
        }

    // Salva un array completo di record
    private func saveRecords(_ records: [SessionRecord]) {
        do {
            let data = try JSONEncoder().encode(records)
            UserDefaults.standard.set(data, forKey: key)
        } catch {
            print("Failed to encode session records: \(error)")
        }
    }

    // Aggiunge un singolo nuovo record e salva
    func addRecord(_ record: SessionRecord) {
        var records = loadRecords()
        records.append(record)
        saveRecords(records)
    }
}
