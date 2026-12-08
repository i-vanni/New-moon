# New Moon 🌙

Un'app iOS per note, sintesi intelligenti e suggerimenti di promemoria.

## Funzionalità

- Creazione, modifica ed eliminazione di note.
- Ricerca nei titoli e nei contenuti.
- Categorie e note fissate in cima.
- Area dedicata alla sintesi della nota.
- Suggerimenti di promemoria basati sul testo.
- Elaborazione progettata per Apple Foundation Models su iOS 26 e dispositivi compatibili con Apple Intelligence.
- Fallback locale minimo per i dispositivi non compatibili.

> La funzione AI definitiva deve essere compilata con Xcode 26 e testata su iOS 26 su un dispositivo Apple Intelligence. Il file di servizio contiene un fallback locale finché il collegamento all'API Foundation Models non viene completato nel progetto.

## Avvio

1. Apri `NewMoon.xcodeproj` su macOS.
2. Seleziona iOS 26 per testare la piena integrazione Apple Intelligence.
3. Premi **Run** (▶︎).

Le note vengono salvate localmente sul dispositivo con `AppStorage`.
