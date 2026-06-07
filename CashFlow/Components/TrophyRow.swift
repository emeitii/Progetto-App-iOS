//
//  TrophyRow.swift
//  CashFlow
//
//  Scopo: Componente visivo riutilizzabile che rappresenta la cella di un obiettivo (Trofeo).
//         Gestisce dinamicamente due stati grafici differenti: lo stato "Bloccato" (con barra di
//         progresso azzurra) e lo stato "Sbloccato" (con finitura dorata ed emblema di spunta).
//  Tecnologie: SwiftUI (HStack, ProgressView, animazioni di transizione, proprietà computate).
//

import SwiftUI

/// Cella personalizzata (Row View) progettata per popolare la lista degli obiettivi sbloccabili.
/// Adatta il design del badge, i colori tipografici e la visibilità della barra di avanzamento
/// in base al raggiungimento o meno dei target finanziari dell'utente.
struct TrophyRow: View {
    
    // MARK: - Properties (Input Parameters)
    
    /// Il modello dell'obiettivo statico da mostrare.
    let trophy: Trophy
    
    /// Il valore numerico dei progressi correnti accumulati dall'utente (es. 45 transazioni inserite).
    let currentValue: Int
    
    /// Il valore percentuale (da 0.0 a 1.0) calcolato che indica il completamento dell'obiettivo.
    let progress: Double
    
    /// Flag booleano calcolato dal ViewModel. Specifica se l'utente ha soddisfatto i requisiti del trofeo.
    let isUnlocked: Bool
    
    // MARK: - View Body
    var body: some View {
        HStack(spacing: 16) { // Distanza generosa per separare nettamente l'icona dalle informazioni testuali
            
            // 1. Icona Badge (Sotto-componente estratto)
            badgeIcon
            
            // 2. Info e Progresso (VStack ad allineamento sinistro)
            VStack(alignment: .leading, spacing: 6) {
                // Titolo del Trofeo (Es: "Pioniere")
                Text(trophy.title)
                    .font(.headline)
                    // Colore primario (nero/bianco) se sbloccato, attenuato (grigio) se ancora bloccato
                    .foregroundColor(isUnlocked ? .primary : .secondary)
                
                // Descrizione dell'obiettivo (Es: "Inserisci la tua prima transazione")
                Text(trophy.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2) // Impedisce a descrizioni troppo lunghe di compromettere l'altezza della riga
                
                // Barra di monitoraggio: visibile esclusivamente se il trofeo NON è stato ancora conquistato
                if !isUnlocked {
                    progressTracker
                }
            }
            
            // Elemento distanziatore per spingere l'emblema di sblocco sul margine destro
            Spacer()
            
            // 3. Status di Sblocco (Elemento condizionale)
            if isUnlocked {
                Image(systemName: "checkmark.seal.fill") // Sigillo con spunta di Apple, simbolo di certificazione ufficiale
                    .font(.title2)
                    .foregroundColor(.green)
                    /// Applica una transazione di scaling. Se l'utente sblocca l'obiettivo in tempo reale
                    /// mentre la schermata è aperta, il sigillo apparirà con una micro-animazione pop piacevole.
                    .transition(.scale)
            }
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - Sotto-componenti UI (Code Decomposition)
    
    /// Genera l'emblema circolare del trofeo.
    /// Modifica lo sfondo e l'icona in oro (`.yellow`) se sbloccato, o in grigio (`.secondary`) se bloccato.
    private var badgeIcon: some View {
        ZStack {
            Circle()
                // Giallo/Oro sfumato per trasmettere il concetto di premio (Aesthetic)
                .fill(isUnlocked ? Color.yellow.opacity(0.15) : Color.secondary.opacity(0.1))
                .frame(width: 56, height: 56)
            
            Image(systemName: trophy.icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(isUnlocked ? .yellow : .secondary)
        }
    }
    
    /// Genera la barra di avanzamento orizzontale e il contatore testuale.
    private var progressTracker: some View {
        VStack(alignment: .trailing, spacing: 4) {
            /// `min(progress, 1.0)` è una misura di programmazione difensiva: impedisce alla `ProgressView`
            /// di superare visivamente il 100% nel caso in cui i conteggi utente superino il target stabilito.
            ProgressView(value: min(progress, 1.0))
                .tint(.blue) // Barra di colore blu per differenziarsi dall'oro del premio finale
                .scaleEffect(x: 1, y: 1.2) // Rende la barra leggermente più spessa e facile da leggere
            
            // Contatore testuale numerico (Es: "45 / 100")
            Text("\(currentValue) / \(trophy.targetValue)")
                .font(.system(size: 10, weight: .bold, design: .monospaced)) // Font a spaziatura fissa (monospaced), perfetto per i dati numerici
                .foregroundColor(.blue)
        }
        .padding(.top, 4)
    }
}
