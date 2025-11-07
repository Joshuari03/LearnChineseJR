import SwiftUI
import Charts

struct StatisticsView: View {
    @State private var records: [SessionRecord] = []

    // Proprietà calcolata per l'elenco ordinato, utile per l'eliminazione
    private var sortedRecords: [SessionRecord] {
        records.sorted(by: { $0.date > $1.date })
    }

    var body: some View {
        NavigationView {
            VStack {
                if records.isEmpty {
                    Text("No session data found.\nComplete a study session to see your progress!")
                        .font(.headline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding()
                } else {
                    Chart(records) { record in
                        LineMark(
                            x: .value("Date", record.date),
                            y: .value("Score", record.score)
                        )
                        PointMark(
                            x: .value("Date", record.date),
                            y: .value("Score", record.score)
                        )
                        .annotation(position: .top) {
                            Text("\(Int(record.score))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .chartYScale(domain: 0...100)
                    .padding()
                    
                    List {
                        // Usiamo la nuova proprietà calcolata 'sortedRecords'
                        ForEach(sortedRecords) { record in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Deck: \(record.deckName)")
                                        .font(.headline)
                                    Text(record.date, style: .date) + Text(" at ") + Text(record.date, style: .time)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text("\(Int(record.score))%")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(record.score > 75 ? .green : (record.score > 40 ? .orange : .red))
                            }
                        }
                        // --- NUOVO: Modificatore Swipe-to-Delete ---
                        .onDelete(perform: deleteRecord)
                    }
                }
            }
            .navigationTitle("My Progress")
            .onAppear {
                records = StatisticsStore.shared.loadRecords()
            }
        }
    }
    
    // --- NUOVA FUNZIONE: Per gestire l'eliminazione ---
    func deleteRecord(at offsets: IndexSet) {
        // 1. Trova gli ID dei record da eliminare basandoti sull'elenco ordinato
        let idsToDelete = offsets.map { sortedRecords[$0].id }
        
        // 2. Rimuovi i record dall'array di stato principale (@State)
        records.removeAll { record in
            idsToDelete.contains(record.id)
        }
        
        // 3. Salva l'array aggiornato in UserDefaults
        StatisticsStore.shared.replaceRecords(with: records)
    }
}
