//
//  NotificationManager.swift
//  CashFlow
//
//  Scopo: Manager centralizzato (Service Class) incaricato di gestire il ciclo di vita
//         delle notifiche locali push, dalla richiesta dei permessi alla pianificazione oraria.
//  Design Pattern: Singleton (`instance`) per garantire un unico punto di accesso condiviso.
//  Tecnologie: Framework UserNotifications nativo di iOS.
//

import UserNotifications
import Foundation

class NotificationManager {
    
    // MARK: - Singleton Instance
    /// Istanza statica condivisa (Singleton). Impedisce la creazione di istanze multiple
    /// della classe, centralizzando la gestione del centro notifiche in tutta l'app.
    static let instance = NotificationManager()
    
    /// Costruttore privato per forzare l'utilizzo esclusivo dell'istanza condivisa Singleton.
    private init() {}
    
    // MARK: - Autorizzazioni di Sistema
    
    /// Richiede esplicitamente all'utente l'autorizzazione per inviare notifiche push locali.
    /// - Parameter completion: Closure di callback che restituisce l'esito booleano (`true` se concesso).
    /// Assicura il ritorno sul `DispatchQueue.main` (Main Thread) per aggiornare in sicurezza l'eventuale UI.
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
    
    // MARK: - Pianificazione Notifiche (Push Scheduling)
    
    /// Schedula le notifiche push locali ricorrenti del piano di engagement dell'applicazione.
    /// Sfrutta un approccio difensivo rimuovendo prima le notifiche pendenti per prevenire duplicazioni orarie.
    func scheduleNotifications() {
        // Pulizia preventiva della coda delle notifiche pendenti
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        // 1. Notifica Pomeridiana (Pianificata per le ore 15:00)
        // Obiettivo: Catturare le micro-spese o i pranzi effettuati nella prima parte del giorno.
        createNotification(
            id: "daily_check_15",
            title: "Check-up Pomeridiano 💸",
            body: "Hai fatto qualche spesa oggi? Registrala subito per tenere il tuo CashFlow aggiornato!",
            hour: 15,
            minute: 0
        )
        
        // 2. Notifica Serale (Pianificata per le ore 21:30)
        // Obiettivo: Promemoria di fine giornata prima del riposo per mantenere i dati storici precisi.
        createNotification(
            id: "daily_check_21",
            title: "Resoconto di fine giornata 🌙",
            body: "Prima di rilassarti, assicurati di aver inserito tutte le transazioni di oggi.",
            hour: 21,
            minute: 30
        )
    }
    
    // MARK: - Annullamento Notifiche
    
    /// Svuota completamente la coda delle notifiche locali in background.
    /// Chiamata quando l'utente disattiva i promemoria dalle impostazioni dell'app o effettua il logout.
    func cancelNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // MARK: - Private Helper Methods
    
    /// Metodo privato di supporto per incapsulare la logica di creazione di una richiesta di notifica basata su calendario.
    /// - Parameters:
    ///   - id: Identificativo univoco della notifica (usato da iOS per sovrascrivere o identificare la push).
    ///   - title: Il titolo principale visibile nel banner.
    ///   - body: Il testo descrittivo o la Call to Action per l'utente.
    ///   - hour: L'ora del giorno (formato 24h) in cui attivare il trigger.
    ///   - minute: Il minuto esatto in cui attivare il trigger.
    private func createNotification(id: String, title: String, body: String, hour: Int, minute: Int) {
        // Configurazione del contenuto informativo e multimediale della notifica
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default // Utilizza il suono di notifica standard di iOS
        
        // Scomposizione della data per impostare un trigger basato sull'orario quotidiano
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        // Trigger di tipo Calendario: impostato con `repeats: true` per ripetersi ogni giorno alla stessa ora
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        // Assemblaggio della richiesta finale unendo ID, Contenuto e Trigger temporale
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        // Iniezione della richiesta nel centro notifiche del sistema operativo iOS
        UNUserNotificationCenter.current().add(request)
    }
}
