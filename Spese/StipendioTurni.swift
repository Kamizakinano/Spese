import Foundation
import SwiftData

// Stipendio stimato dall'app Turni: arriva con l'indirizzo spese://stipendio?importo=1980.50
// e diventa l'entrata prevista del prossimo stipendio (Prossimi 30 giorni).
let turniSalaryKey = "stipendioDaTurni"
let turniSalaryDateKey = "stipendioDaTurniData"

/// L'importo scritto nell'indirizzo (accetta punto o virgola), nil se non è un numero positivo.
func turniSalaryAmount(from url: URL) -> Double? {
    guard url.host == "stipendio",
          let q = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "importo" })?.value,
          let v = Double(q.replacingOccurrences(of: ",", with: ".")), v > 0 else { return nil }
    return v
}

/// Salva la stima. Se lo stipendio automatico è acceso, ne aggiorna anche l'importo.
func applyTurniSalary(_ amount: Double, ctx: ModelContext, defaults: UserDefaults = .standard) {
    defaults.set(amount, forKey: turniSalaryKey)
    defaults.set(Date(), forKey: turniSalaryDateKey)
    if let a = (try? ctx.fetch(FetchDescriptor<Account>()))?.first, a.salaryAmount > 0 {
        a.salaryAmount = amount
        try? ctx.save()
    }
}
