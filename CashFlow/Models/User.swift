//
//  User.swift
//  CashFlow
//
//  Scopo: Struttura dati (Struct) che rappresenta il profilo dell'utente registrato.
//         Memorizza le informazioni anagrafiche, le credenziali di accesso e le preferenze di sistema.
//  Tecnologie: Foundation, Codable (per consentire il salvataggio sicuro e la lettura in JSON tramite UserDefaults).
//

import Foundation

/// Rappresentazione del profilo utente all'interno di CashFlow.
/// Implementa il protocollo `Codable` per permettere la conversione automatica dell'intero profilo
/// in formato JSON, facilitando il salvataggio locale e sicuro all'interno delle `UserDefaults`.
struct User: Codable {
    
    // MARK: - Informazioni Anagrafiche
    
    /// Il nome proprio dell'utente (inserito in fase di registrazione).
    var nome: String
    
    /// Il cognome dell'utente.
    var cognome: String
    
    /// Il nickname o nome utente scelto per la personalizzazione del profilo.
    var username: String
    
    /// La data di nascita dell'utente, utile per eventuali statistiche demografiche o controlli d'età.
    var dataNascita: Date
    
    // MARK: - Credenziali di Accesso & Sicurezza
    
    /// L'indirizzo email dell'utente. Viene utilizzato come identificativo principale per il login.
    var email: String
    
    /// La password crittografata o testuale per l'autenticazione locale alla schermata di accesso.
    var password: String
    
    // MARK: - Preferenze Utente
    
    /// Flag di controllo per la gestione del canale di notifiche push locali per l'utente specifico.
    var notificationsEnabled: Bool = false
    
    // MARK: - Proprietà Computate (Interfaccia Grafica)
    
    /// Restituisce il nome completo formattato.
    /// Questa proprietà è estremamente comoda all'interno delle View (come la Dashboard o la schermata Impostazioni)
    /// per mostrare un messaggio di benvenuto caloroso e professionale senza dover concatenare le stringhe ogni volta.
    var displayName: String {
        return "\(nome) \(cognome)"
    }
}
