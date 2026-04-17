import UserNotifications

class NotificationManager {
    static let instance = NotificationManager() // Singleton
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
    
    func scheduleNotifications() {
        // Rimuoviamo notifiche vecchie per non duplicarle
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        // 1. Notifica Pomeridiana (15:00)
        createNotification(
            id: "daily_check_15",
            title: "Check-up Pomeridiano 💸",
            body: "Hai fatto qualche spesa oggi? Registrala subito per tenere il tuo CashFlow aggiornato!",
            hour: 15,
            minute: 0
        )
        
        // 2. Notifica Serale (21:30)
        createNotification(
            id: "daily_check_21",
            title: "Resoconto di fine giornata 🌙",
            body: "Prima di rilassarti, assicurati di aver inserito tutte le transazioni di oggi.",
            hour: 21,
            minute: 30
        )
    }
    
    func cancelNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    private func createNotification(id: String, title: String, body: String, hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
}
