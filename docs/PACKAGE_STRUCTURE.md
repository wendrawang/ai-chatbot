# Penempatan file DesignKit dan TanyaAI

Pola repository adalah **fungsi/pemilik → jenis file → implementasi**.

## Aturan penempatan

| Jenis | Tempat dan batas tanggung jawab |
| --- | --- |
| Tampilan | `Views/`: SwiftUI View, UIView, cell, Shape, ButtonStyle, dan adapter representable. Menerima data/binding/callback. |
| Data | `Models/`: nilai pesan, konfigurasi, payload, enum, dan state. Model boleh memiliki initializer/mapping data. |
| Controller UIKit | `Controllers/`: lifecycle UIViewController, table, atau hosting controller. |
| Protocol internal komponen | `Protocols/`: kontrak perilaku milik komponen, seperti `HostedContentAttaching`. |
| Extension bantu | `Extensions/`: accessor atau transform pada tipe yang sudah ada, misalnya `Array+ChatMessage`. |
| Modifier tampilan bersama | `ViewModifiers/` dalam pemiliknya, seperti `Foundations/Appearance`. |
| Key resource | `Keys/`: nama copy, ikon, identifier, dan tautan. Tidak dikategorikan sebagai model bisnis. |
| Parsing/decoding/formatting | Folder tugas tersebut, seperti `Markdown/Parsing` dan `ConversationList/Formatting`. |
| Nilai desain | `Tokens/`; `Tokens/Generated` tetap dimiliki export engine. |
| File resource | `Resources/`: font, lisensi, xcassets, dan localization; tidak berisi source Swift. |

Nama folder menjelaskan tugas, bukan hanya bentuk Swift-nya. Tidak semua `struct` masuk
`Models`: `TanyaAIHost` adalah pintu konfigurasi host dan tetap di `Bridging`.
`TanyaAIBridge` adalah pemilik sesi sehingga tetap di root `Session`, bersama extension
implementasi connection/turn. `FontLoader` juga tetap di root fungsi `Typography`.

Extension yang membagi implementasi satu tipe tetap bersama tipe tersebut:
`ChatTableController+Scroll` ada di `Controllers`, dan `MarkdownParser+Inline` di
`Parsing`. Extension accessor/transform yang dipakai caller masuk `Extensions`.
Helper private kecil tetap di file pemilik dengan MARK Helpers/Actions; jangan
membuat satu file atau folder untuk setiap computed property.

Komponen mandiri satu file, seperti `ActionCard`, `RemoteImage`, atau `TextChip`,
tetap langsung di kelompok fungsinya. `ComposerSection` dan `FollowUpsSection` juga
cukup satu file dalam bagian Chat masing-masing. Folder jenis file dipakai pada
pemilik yang memiliki beberapa bagian; tidak perlu membuat folder kosong agar seragam.

## DesignKit

`Components` dibagi berdasarkan fungsi UI: `Actions`, `Images`, `Inputs`, `Lists`,
`Markdown`, `Messages`, dan `Screen`. Komponen beberapa file memiliki folder pemilik,
kemudian `Models`, `Views`, atau jenis lain yang memang dipakai.

Contoh penempatan yang sudah diterapkan:

- `Components/Inputs/MessageComposer/Views/MessageComposer.swift`: susunan composer; selama field tidak diketik
  mengirim `.bottom` lewat `ScreenFooterPlacementKey` agar keyboard dari konten menutupi footer `ScreenScaffold`.
  Lapisan `focusArea` di belakang field mengubah tap di padding kartu menjadi `focusRequest` untuk
  `GrowingTextInput`.
- `Components/Screen/ScreenFooterPlacement.swift` dan `ScreenFooterPlacementKey.swift`: letak footer saat keyboard
  tampil; tanpa preference footer tetap mengikuti keyboard. `ScreenFooterTopKey.swift` mengukur tepi atas footer
  untuk jarak bawah konten.
- `Components/Inputs/MessageComposer/Models/MessageComposerAction.swift`: jenis aksi.
- `Components/Inputs/MessageComposer/Extensions/MessageComposerAction+Icon.swift`: pemetaan ikon aksi.
- `Components/Lists/HostedTable/Views/HostingTableViewCell.swift`: cell berisi view SwiftUI.
- `Components/Lists/HostedTable/Controllers/EmbeddedHostingController.swift`: controller khusus containment.
- `Components/Markdown/Models/MarkdownDocument.swift`: Markdown yang sudah di-parse.
- `Components/Markdown/Parsing/MarkdownParser.swift`: parsing dokumen.
- `Components/Markdown/Views/MarkdownContent.swift`: rendering dokumen.
- `Components/Inputs/FormField/Views/`: `SelectField` (membuka daftar pilihan), `TextInputField`, `ToggleRow`, dan
  `FieldFrame` (label, isi, error merah) yang dipakai bersama; kotak field di `ViewModifiers/FieldBox.swift` (padding
  di atas `cardStyle`).
- `Components/Lists/OptionList/`: isi sheet daftar pilihan (`OptionList`), satu atau banyak pilihan, dengan state loading.
- `Components/Inputs/PinEntry/`: isi sheet PIN (`PinEntry`): `Models/PinPadKey` susunan keypad dan aturan input,
  `Views` titik, tombol keypad, dan `PinEntry`.
- `Components/Actions/FilledButton.swift`: tombol selebar wadah; `.regular` (Konfirmasi, Pilih), `.outlined` (aksi
  kedua bergaris seukuran `.regular`, mis. Batalkan di form atau di kartu antre), dan `.link` (teks kecil bergaris
  bawah).
- `Components/Feedback/LoadingIndicator.swift`: spinner untuk memuat data (history pertama, ikon kartu, daftar pilihan).
- `Components/Feedback/TypingDots/`: titik memantul (`Views/TypingDots`); `Models/TypingDotsStyle` memilih `.loader`
  (abu text secondary, jawaban bot atau form intent disiapkan) atau `.inline` (kecil warna tema di kiri teks agen
  mengetik). Keduanya polos dan memudar saat turun.
- `Components/Feedback/StatusCaption.swift`: teks status kecil (agen mengetik, gagal memuat form intent).
- `Components/Feedback/ConfirmationPrompt.swift`: isi bottom sheet konfirmasi (judul, keterangan, aksi utama dan
  tombol batal bertumpuk sebagai footer), mis. konfirmasi End Session.
- `Components/Feedback/ActionBanner/Views/ActionBanner.swift` (+ `Models/ActionBannerTone.swift`): bar status
  selebar layar dengan teks dan, bila ada, tombol kecil merah, mis. bar sesi agen di bawah header. Tanpa tombol
  menjadi snackbar yang tetap setinggi bar bertombol (bisa menutupi bar lain); `ActionBannerTone` memilih latar
  gelap (`.neutral`) atau oranye (`.warning`, mis. lampiran ditolak).
- `Components/Feedback/Snackbar/Views/Snackbar.swift` (+ `Models/SnackbarMessage.swift`): pemberitahuan
  error/warning tanpa tombol di atas `ActionBanner`; fade, dibacakan VoiceOver, hilang sendiri setelah
  `CustomMotion.snackbarVisible`. Pesan baru (id baru) mengulang hitungan. Pemakai memegang state `SnackbarMessage?`
  dan posisinya; penolakan lampiran memetakan alasannya lewat `SnackbarMessage(rejection:locale:)` di TanyaAI.
- `Components/Messages/FileCard/Views/FileCard.swift` (+ `Models/FileCardStatus.swift`, `Models/FileCardKind.swift`):
  kartu satu file mengikuti Figma "Lihat Detail": baris file (kotak ikon merah dokumen/gambar, nama satu baris) di
  dalam kartu luar, lalu baris bawah setinggi tombol. Hanya tombol pill di baris bawah yang bisa diketuk; status
  mengirim/siap/gagal hanya mengganti baris bawah dan warna kotak ikon, jadi tingginya tetap. TanyaAI memakainya untuk
  lampiran nasabah (`AttachmentMessageRow`).
- `Components/Feedback/TypingDots/`: tiga titik memantul bergiliran dan memudar saat turun; tinggi termasuk jarak
  pantul, diam dan pekat saat Reduce Motion.
- `Components/Lists/SeparatorLine.swift`: garis pemisah 1 pt (daftar, tabel Markdown, di atas composer).
- `Components/Screen/BottomSheet/Models/BottomSheetMaxHeight.swift`: batas tinggi, di bawah status bar atau bagian layar.
- `Components/Screen/BottomSheet/Models/BottomSheetLayout.swift`: batas tinggi dan letak sheet dari safe area, layar
  tanpa notch, dan keyboard.
- `Components/Screen/BottomSheet/Views/BottomSheet.swift`: permukaan sheet, grabber, scroll bila isi melewati batas,
  footer yang menempel, dan kunci tutup.
- `Components/Screen/BottomSheet/ViewModifiers/BottomSheetPresenter.swift`: latar gelap, posisi, animasi masuk, dan
  mengikuti keyboard (`Extensions/Notification+KeyboardTop.swift`).
- `Components/Screen/BottomSheet/Extensions/View+BottomSheet.swift`: `.bottomSheet(isPresented:)`,
  `.bottomSheet(item:)`, dan `.bottomSheetFooter`, satu-satunya pintu publiknya; `Binding+Presence.swift` mengubah
  nilai optional menjadi ada/tidaknya sheet.
- Footer yang menempel: `ViewModifiers/BottomSheetFooterModifier.swift` menitipkan footer lewat
  `Models/BottomSheetFooterKey.swift`; `Models/BottomSheetFooterPlacement.swift` dan
  `Extensions/EnvironmentValues+BottomSheet.swift` memberi tahu isi bahwa ia berada di dalam sheet.
- `Foundations/Typography/Models/DesignFontRole.swift`: peran teks (face + ukuran);
  `Extensions/View+DesignFont.swift` = `.designFont(role)`.

`Foundations` berisi dukungan lintas komponen: `Typography`, `Iconography`,
`Appearance`, dan `Accessibility`. `Extensions` pada root DesignKit hanya untuk
fungsi kecil lintas komponen: artwork scaling, hex color, locale resource, dan
scroll progress. Service bisnis, validasi rekening, serta flow transfer milik host.

## TanyaAI

| Pemilik | Isi |
| --- | --- |
| `Bridging` | `TanyaAIHost`, kontrak transport host, serta error transport. |
| `Features/Chat/ChatScreen` | Menyusun header, daftar, composer, dan lifecycle halaman. |
| `Chat/Welcome` | `Models` untuk data sambutan; `Views` untuk section welcome. Welcome tetap bagian Chat. |
| `Chat/Composer` | Draft lokal dan callback kirim/stop. |
| `Chat/FollowUps` | Saran pertanyaan berikutnya. |
| `Chat/Messages` | `Models` nilai pesan, `Views` bubble, `Extensions` merge pesan. |
| `Chat/ConversationList` | `Models` item/state/action/input/hari; `Views` baris dan table adapter; `Controllers` table/scroll; `Formatting` tanggal; `Extensions` penyusunan baris. |
| `Chat/Session` | `TanyaAIBridge`, connection/turn, kebijakan backoff, dan `Models` state sesi (`ChatTurn`, `UserTypingSignal`, `LiveAgentScope`). |
| `Chat/Gateway` | `Models` kontrak respons/event/history, `Decoding`, `Streaming`, serta metadata protokol. HTTP tetap host. |
| `Chat/Keys` | Key copy, image, identifier, tautan, dan `Extensions` accessor-nya. |
| `Chat/Intents` | `Models/ChatIntent` daftar intent dari gateway. |
| `Chat/Intents/<Nama>` | Satu folder per intent, nama sama dengan case `ChatIntent`. `LiveAgent`: `Models` kartu status, `Extensions` copy kartu, kartu selesai dari history, dan penyisipan kartu ke daftar, `Views` kartu, pesan agen, dan indikator mengetik. |

Saat bagian berbeda membutuhkan model yang sama, letakkan pada pemilik bersama
terdekat. Model khusus Welcome tetap di `Welcome/Models`; model yang benar-benar
lintas bagian Chat boleh di `Chat/Models` saat kebutuhan itu ada. Jangan membuat
satu folder `Models` atau `Views` besar untuk seluruh package.

Urutan kerja saat ini:

```text
Host membuat transport + TanyaAIBridge + TanyaAIHost
    → ChatScreen menjalankan lifecycle sesi
    → Session memanggil transport host: init → history → SSE
    → Gateway decode; Messages menyiapkan nilai pesan dan Markdown
    → ConversationList memperbarui baris berdasarkan ID
    → MessageRow merender dengan komponen DesignKit

Composer / Welcome / FollowUps
    → aksi ke TanyaAIBridge
    → transport host
    → ack/event kembali melalui Session
```

Host membuat bridge sekali selama halaman terbuka. Folder bukan batas module Swift;
`import DesignKit`, `import TanyaAI`, dan API publik tidak berubah karena pemindahan.
Perubahan `onOpenLink` menjadi `String` dan perbaikan back iOS 15 sudah berasal dari
PR #52 di basis `startingpoint`; keduanya dipertahankan pada struktur ini.

## Pola intent

Intent pertama adalah `LiveAgent` (serah terima ke agen manusia). Flow ini digerakkan event gateway,
bukan form host, jadi decode tetap di `Gateway`, state dan aksi `leave-agent` di `Session`
(`TanyaAIBridge+LiveAgent`, `TanyaAIBridge+LeaveAgent`), dan hanya nilai yang dilihat nasabah di `Intents/LiveAgent`:

```text
TanyaAI/Features/Chat/Intents/LiveAgent/
├── Models/
│   ├── AgentSessionScan.swift
│   ├── LiveAgentNotice.swift
│   └── LiveAgentNoticeKind.swift
├── Extensions/
│   ├── Array+AgentSession.swift
│   ├── Array+LiveAgentNotice.swift
│   └── LiveAgentNoticeKind+Copy.swift
└── Views/
    ├── AgentSessionBanner.swift
    ├── LiveAgentMessageRow.swift
    └── LiveAgentNoticeCard.swift
```

Komponen visualnya generik di DesignKit: `NoticeCard` (slot aksi untuk tombol batal kartu antre), `SenderMessageCard`,
`TypingDots` + `StatusCaption` (agen mengetik, langsung di `ChatListRow`), `ActionBanner` (bar sesi agen), `Snackbar` (lampiran
ditolak), `ConfirmationPrompt`
(konfirmasi End Session, sebagai `ChatSheet.leaveAgent` di `Sheets/ViewModifiers/ChatSheetModifier.swift`), dan
`FilledButton` varian `.outlined`.
Tombol lampiran adalah parameter `attachment` milik `MessageComposer`; kunci field selama kartu Switching adalah
parameter `isInputEnabled`-nya. Lampiran yang dikirim adalah `LocalQuestion` berisi `.attachment`
(`Messages/Models/LocalQuestionContent.swift`), dikirim lewat `Session/TanyaAIBridge+Attachment.swift`, dan tampil
sebagai `FileCard` lewat `Messages/Views/AttachmentMessageRow.swift`; model salinannya
`Composer/Attachment/Models/ChatAttachmentFile.swift` (+ `Extensions/ChatAttachmentFile+Upload.swift` untuk base64).

### Menambah intent: langkah yang sudah punya pola

Ikuti `LiveAgent`. Daftar ini urut dari data ke tampilan; hampir semuanya dijaga compiler karena berupa `switch`
tanpa `default`, jadi case baru yang belum ditangani gagal di-build, bukan diam-diam tidak tampil.

| # | Yang ditambah | Tempat | Contoh di `LiveAgent` |
| --- | --- | --- | --- |
| 1 | Case intent dengan nilai gateway-nya | `Intents/Models/ChatIntent.swift` | `liveAgent = "handover-to-agent"` |
| 2 | Folder intent, nama sama dengan case | `Intents/<Nama>/{Models,Extensions,Views}` | `Intents/LiveAgent` |
| 3 | Bentuk data dari gateway (bila ada event atau field baru) | `Gateway/Models` + case di `ChatEvent` | `WireSystemNotice`, `ChatEvent.notice` |
| 4 | State dan aksi sesi | Satu file `Session/TanyaAIBridge+<Nama>.swift`; state-nya satu value type | `TanyaAIBridge+LiveAgent`, `UserTypingSignal` |
| 5 | Endpoint chat-gateway baru (bila ada) | Method di `TanyaAIChatTransport`. Service intent disediakan lewat `TanyaAIHostServices`. | `leaveAgent`, `sendTyping` |
| 6 | Baris di daftar chat | Case di `ChatListItem` dan `ChatListItemID`, jarak di `topSpacing`, tampilan di `ChatListRow` | `liveAgentNotice`, `leaveAgentQueue`, `agentTyping` |
| 7 | Posisi baris di antara pesan | Extension di `Intents/<Nama>/Extensions`, dipanggil dari `ChatScreen.listItems` | `Array+LiveAgentNotice` |
| 8 | Aksi dari baris | Closure di `ChatRowActions`, penerusnya di `ChatTableController.forwardingActions`, isinya di `ChatScreen.rowActions` | `onLeaveAgentQueue` |
| 9 | Tampilan | `Intents/<Nama>/Views`, disusun dari komponen DesignKit | `LiveAgentNoticeCard` memakai `NoticeCard` |
| 10 | Copy dan identifier | Case `ChatCopy` + tiga `Localizable.strings`; `ChatElementIdentifier` | `liveAgent.*` |
| 11 | Test dan contoh | Test mencerminkan Sources; mode sandbox + UI test; frame di `Scripts/mock_gateway.py` | `--live-agent` |

Aturan yang berlaku untuk semua intent:

- State sesi berupa value type yang bisa dites sendiri (`ChatTurn`, `UserTypingSignal`); `TanyaAIBridge` hanya
  memegang satu properti per state dan menjalankan efeknya (kirim, pewaktu). Jangan menambah deretan `Bool` lepas.
- `seq` atau id dari gateway yang dijadikan id baris harus dijaga unik sebelum sampai ke table: table crash bila
  menerima id ganda (lihat `visibleLiveAgentNotices` dan `[ChatListItem](rows:)`).
- Tampilan intent tidak memegang state yang harus bertahan: sel table dipakai ulang, jadi state hidup di luar sel.
- Komponen yang dipakai intent kedua pindah ke DesignKit dengan nama generik; yang sekali pakai tetap di folder intent.

### Intent berbentuk form: yang sudah diputuskan dan yang belum dibangun

Keputusan user 12 November 2026 untuk `request-bank-reference-letter` dan `buy-mutual-funds`; ini menggantikan
rancangan lama (view model per intent di host, coordinator PIN existing):

- Satu mesin form di TanyaAI untuk semua intent form. Setiap intent mendefinisikan field dan aturan form serta
  memetakan hasil ke request host. Jenis field: pilihan lewat bottom sheet (satu atau banyak), teks (termasuk
  nominal dan email), dan toggle.
- Setiap intent menyediakan `IntentFormRules.fields` untuk field yang berlaku dan `fieldsToReset` untuk anak
  langsung. Mesin menerapkan aturan tersebut, membuang nilai field tersembunyi, dan me-reset seluruh turunan
  saat nilai induk berubah. Field nonaktif bebas validasi.
- Validasi hanya saat Konfirmasi: teks kosong = error merah di bawahnya; pilihan kosong paling atas = sheet-nya
  langsung terbuka.
- Daftar pilihan dan service (submit, PIN) milik host; sheet punya state loading selama host mengambil data.
- Tombol Batalkan + Konfirmasi. Konfirmasi membuka sheet PIN: keypad di package, angkanya diteruskan ke host,
  tidak disimpan atau di-log. PIN salah = sheet tetap terbuka dengan error dari host.
- Selesai atau batal menjadi kartu status; di history cukup kartu "pernah request" dari `intent` pesan bot.

Komponen DesignKit yang dipakai mencakup `SelectField`, `TextInputField`, `ToggleRow`, `FilledButton`,
`OptionList`, dan `PinEntry`. Opsi dan PIN dibuka lewat `ChatSheetModifier` bersama sheet lampiran dan End Session.

### Intent berbentuk form

- Intent `request-bank-reference-letter` dari pesan baru di stream membuat satu draft per ID pesan. History
  menampilkan statusnya. `TanyaAIBridge` menyimpan draft dan membersihkannya saat percakapan berganti.
- Host memberikan objek yang conform ke `TanyaAIHostServices` lewat parameter `hostServices:` pada bridge.
  Objek yang sama boleh conform ke `TanyaAIChatTransport` untuk gateway dan `success-id` opsional.
  Bridge memakai `ReferenceLetterService` untuk menjalankan inquiry dan submit Surat Referensi.
- Host melakukan inquiry serta dekripsi email. Jika gagal, kartu tidak tampil dan host menangani pesan atau
  deeplink pembaruan profil. Introduction dan pesan ACK dirender sebagai Markdown, dengan link diteruskan ke host.
- `submit(_:pin:)` memverifikasi PIN lalu mengirim ACK. `ReferenceLetterSubmissionError.pinVerification`
  menahan sheet PIN dengan pesan inline dan input kosong. Setelah host membalas PIN diblokir, keypad aktif lagi.
  Host menerima PIN berikutnya serta mengelola batas percobaan dan status blokir.
  `ReferenceLetterSubmissionError.acknowledgement` menutup sheet PIN dan memanggil
  `presentAcknowledgementError(_:)` pada host setelah sheet hilang. Host menampilkan sheet error miliknya.
- Status submit terikat ke instance form. Jika gateway menyatakan surat selesai lewat stream atau history,
  sheet pilihan atau PIN untuk pesan tersebut ditutup.
- Fase kartu, daftar field, pilihan, dan error validasi ada di data table per ID baris. Table mengukur ulang
  baris yang berubah, termasuk saat ringkasan pilihan membungkus atau form menjadi kartu sukses/batal.

#### Alasan bentuknya

- Service host berada di luar `TanyaAIChatTransport`. Transport tersebut menangani chat-gateway.
- Setiap intent mendefinisikan protocol bertipe di folder intent-nya. Host memetakan model backend ke tipe itu.
- `TanyaAIHostServices` mewajibkan satu properti per intent. Host mengembalikan `nil` untuk service yang
  tidak tersedia. Host tanpa service intent boleh mengosongkan parameter `hostServices:`.
- Package meneruskan PIN sekali per input lengkap. PIN tidak disimpan atau di-log.

```text
TanyaAI/
├── Bridging/
│   └── TanyaAIHostServices.swift
└── Features/Chat/
    ├── Intents/ReferenceLetter/
    │   ├── Models/
    │   │   ├── ReferenceLetterDocumentFormat.swift
    │   │   ├── ReferenceLetterFieldID.swift
    │   │   ├── ReferenceLetterForm.swift
    │   │   ├── ReferenceLetterInquiry.swift
    │   │   ├── ReferenceLetterLayout.swift
    │   │   ├── ReferenceLetterReceipt.swift
    │   │   ├── ReferenceLetterRequest.swift
    │   │   └── ReferenceLetterSubmissionError.swift
    │   ├── Protocols/
    │   │   └── ReferenceLetterService.swift
    │   └── Views/
    │       ├── ReferenceLetterCard.swift
    │       └── ReferenceLetterSheetContent.swift
    └── Session/
        └── TanyaAIBridge+ReferenceLetter.swift
```

Sandbox memakai service tiruan dan stream gateway melalui `--form-demo`. Contoh komponen FormDemo tersedia
melalui `--form-components-demo`. UI test alur Surat Referensi memakai
`--reference-letter-pin-blocked`, `--reference-letter-ack-failure`, dan `--reference-letter-inquiry-failure`
untuk menguji ketiga kegagalan. `--reference-letter-slow-inquiry` menunda inquiry agar perubahan tinggi baris
bisa diukur saat hasilnya datang.

### Kartu bertahap bersama

Intent yang berbentuk satu kartu dengan beberapa langkah (reksa dana sekarang, intent serupa kelak) memakai wadah yang
sama, supaya tiap intent hanya menulis isi langkahnya:

- DesignKit `StepCard`: permukaan kartu, judul, subjudul, garis pemisah, `StepIndicator` (langkah aktif = lingkaran
  berangka, langkah lain = titik), lalu isi.
- TanyaAI `Intents/Views/IntentStepCard`: fase `IntentCardStage` (validasi = titik loading seperti jawaban bot,
  validasi gagal = tanpa kartu, siap = `StepCard`), copy VoiceOver langkah `intent.step`, dan
  `IntentStepCardIdentifiers` untuk UI test. Bagian yang dimuat di dalam kartu memakai spinner `IntentCardLoading`.
- Langkah intent conform ke `IntentStep` (`number`, `title`, `total`), biasanya enum seperti `MutualFundStep`.
- Bagian umum di `Intents/Views` dan `Intents/Models`, tanpa state flow; intent mengisi nilai dan callback:
  `IntentLoad<Value>` (loading/loaded/failed satu request host), `IntentLoadFailure` (pesan + "Coba lagi"),
  `IntentStepActions` (Batalkan/Konfirmasi, spinner saat memeriksa), `IntentTermsSheet` (S&K HTML + "Setuju"),
  `IntentPINSheet` (PIN transaksi, pesan PIN salah, ACK gagal diteruskan setelah sheet tertutup), dan
  `IntentStatusCard` (kartu akhir, "Lihat Bukti Transaksi" opsional). Copy dan identifier UI test-nya `intent.*`.
- Per intent tetap: service host (protocol), flow per pesan yang memegang state `Equatable` (dipublikasikan bridge
  supaya table mengukur ulang baris), isi tiap langkah, sheet pilihan bila perlu, dan pembungkus tipis yang
  menyambungkan flow ke sheet PIN/S&K dan kartu status (mis. `MutualFundPINSheet`). Sambungan chat juga per intent:
  `TanyaAIHostServices`, `ChatIntent`, flow/state/penanda kirim PIN (`message_id`) di bridge, kasus `ChatSheet`,
  `ChatSheetModifier`, `ChatListRow`, dan `ChatIntentCards`.

### Intent reksa dana

- Intent `buy-mutual-funds` dari pesan baru di stream membuat satu `MutualFundFlow` per ID pesan; history
  menampilkan kartu riwayat. Bukan form field: satu kartu bertahap ("Pembelian Reksadana", `StepIndicator` 3 langkah;
  langkah selesai = centang hijau).
- Semua request dipanggil FE lewat `MutualFundService` milik host: `validate()` lebih dulu (throw = kartu
  tidak tampil, host menampilkan alasannya), lalu `products()`, `detail` saat produk dipilih,
  `accounts(currencyCode:)` dan `terms()` saat sheet-nya
  dibuka (`currencyCode` = mata uang produk terpilih), `prepare` lalu `validatePurchase` sebelum PIN, `submit` dengan
  PIN. Produk yang
  request detailnya masih berjalan tidak diminta lagi. Data host dibawa antarlangkah sebagai nilai tertutup:
  `MutualFundDetailContext` dari detail (cache per produk), `MutualFundAccountContext` rekening terpilih (dari
  daftar rekening terakhir), dan `MutualFundTermsContext` S&K yang disetujui (keduanya dibuang saat keluar langkah
  pembelian atau pembelian sukses) ke `prepare`, lalu `MutualFundPreparation` dari `prepare`
  ke `validatePurchase` dan hasilnya ke `submit` (disimpan bersama request yang diperiksa di
  `MutualFundPreparedPurchase`, dibuang bersama request itu). Isi dokumen produk diunduh host (`download`, `Data`)
  lalu dibuka package di QuickLook; link S&K dan bukti transaksi diserahkan ke host (`openLink`,
  `openTransactionReceipt`).
- `products()` = satu daftar penuh dari BE. Tiap produk membawa nama jenis, mata uang, metrik, NAB, nama, dan flag
  di atas profil risiko; daftar jenis dan mata uang dikelompokkan dari sana. Jenis urut kemunculan pertama di BE dan
  tampil apa adanya tanpa copy lokal; mata uang urut abjad per jenis, selalu satu terpilih (tanpa "Semua", default
  yang pertama, dipertahankan saat ganti jenis bila jenis baru memilikinya).
- Langkah 1 (Figma): "Pilih Kategori" dengan jenis reksa dana (sisa lebar, maksimal satu baris lalu "…") dan mata
  uang (selebar isinya), pilihannya di bottom sheet `OptionList` satu pilihan; peringatan bila jenis terpilih punya
  produk dengan `isAboveRiskProfile` dari BE; baris produk (`ValueRow`: nama maksimal dua baris, NAB, badge label +
  angka dari BE seperti "YTM ↗ 7,17%") sesuai urutan BE, lima dulu lalu "Tampilkan lebih banyak/sedikit", atau
  `EmptyState`. "Batalkan" selalu ada dan mengakhiri form.
- Langkah 2: "Informasi Produk" (`KeyValueRow`; dana kelolaan tampil apa adanya dari BE),
  `ProportionBar` alokasi aset (warna BE bila ada, palet bila tidak), dokumen berpasangan. Ketuk dokumen = ikon
  `IconTextButton` menjadi spinner (`isLoading`) dan dokumen lain nonaktif selama host mengunduh; berhasil = salinan
  ditulis ke `TanyaAIBridge.attachmentFolder` (folder unik per dokumen, `FileManager+MutualFundDocument`) lalu
  QuickLook halaman lewat `ChatRowActions.onPreviewFile`, sama seperti "Lihat Detail" lampiran. Salinan di-cache per
  produk dan dokumen (`MutualFundDocumentKey`, karena `id` dokumen bisa sama antarproduk); gagal = error host, tombol
  aktif lagi. Batalkan/Konfirmasi atau `success-id` dari stream/history selama unduhan = hasilnya diabaikan
  (`documentRequestID`), tanpa QuickLook atau error di langkah lain. Folder diminta lewat `onDocumentFolder` (nil = halaman ditutup): unduhan yang terlambat tidak
  ditulis, dan folder yang dibuat ulang oleh penulisan yang sedang berjalan dihapus lagi. Batalkan = kembali ke daftar
  dengan pilihan sebelumnya; Konfirmasi = langkah 3.
- Langkah 3: kepala produk (logo/inisial, jenis, "Sesuai/Tidak Sesuai" dari `isAboveRiskProfile`), sumber dana
  (`SelectField`, kosong sampai dipilih dari sheet, tanpa rekening bawaan), nominal (`AmountField`:
  `UITextField` yang memformat setiap ketikan, pemisah ribuan/desimal sesuai bahasa, pecahan maksimal dua digit),
  S&K (sheet tinggi maksimum berisi `HTMLContent` + tombol Setuju di bawah), biaya sudah termasuk (selalu aktif).
  Konfirmasi = `prepare` (isi kartu tetap terlihat tapi terkunci, Konfirmasi jadi spinner); gagal = error host. Ada
  `confirmation` = sheet konfirmasi (`ConfirmationPrompt`); Konfirmasi di sheet = `validatePurchase` dengan kartu terkunci,
  Batalkan = kembali ke kartu. Tanpa konfirmasi = `validatePurchase` langsung. Validasi lolos = sheet PIN
  (`TransactionPIN`, bersama Surat Referensi). PIN ditolak = pesan di bawah titik; ACK gagal = sheet ditutup lalu
  error host. Sukses = kartu hasil dengan "Lihat Bukti Transaksi" (deeplink host) dan `success-id` ke gateway.
- Grafik tidak ada di desain terbaru; `LineChart` dan `ChoiceChip` sudah dihapus.
- `MutualFundState` ada di data table per ID baris, jadi setiap perubahan mengukur ulang baris kartu. Nominal,
  daftar rekening, dan S&K di luar state supaya mengetik tidak mengukur ulang baris. Halaman yang dinonaktifkan host
  (`isEnabled`) menonaktifkan kartu lewat `ChatRowInputs`.
- `HTMLContent` (DesignKit `Components/Web`) satu-satunya pengecualian aturan tanpa HTML renderer: hanya untuk S&K dari
  API. `WKWebView` tanpa JavaScript konten, data store non-persisten, tanpa scroll sendiri; link diteruskan ke host.
  `HTMLContentStyle.original` (dipakai S&K reksa dana) menampilkan HTML BE apa adanya; `.design` (bawaan) membungkus
  dengan Fira Sans dan warna token.

```text
Features/Chat/Intents/
├── Models/TransactionPIN.swift   (panjang dan validasi PIN, dipakai Surat Referensi dan reksa dana)
└── MutualFund/
    ├── Extensions/   (copy per jenis/langkah, MutualFundFlow+Review, MutualFundFlow+Purchase,
    │                  MutualFundFlow+Confirmation, FileManager+MutualFundDocument)
    ├── Formatting/   (MutualFundFormat, MutualFundAllocationColors)
    ├── Models/       (model host publik, MutualFundCatalog, MutualFundListing, MutualFundReview, MutualFundPurchase,
    │                  MutualFundState, MutualFundFlow, MutualFundDocumentKey)
    ├── Protocols/MutualFundService.swift
    └── Views/        (MutualFundCard, CatalogSection, ReviewSection, PurchaseSection, StepActions, ProductHeader,
                       DocumentList, StatusCard, ChoiceSheet, TermsSheet, ConfirmationSheet, PINSheet, Failure)
```

Sandbox: `--mutual-fund-demo` (data fiktif), `--mutual-fund-invalid`. Bersama
`--late-message`, kartu datang sendiri tanpa mengetik (keyboard tidak menutupi kartu, untuk screenshot).

## Panduan developer berikutnya

1. Tentukan pemilik fungsi: komponen generik DesignKit, bagian Chat, atau bisnis host.
2. Tentukan jenis file dengan tabel di atas. Gunakan folder yang sudah ada bila sesuai.
3. Letakkan data dan helper dekat pemilik; naikkan cakupan hanya bila ada pemakai nyata lain.
4. Ikuti [pola view](VIEW_TEMPLATE.md): input/state, initializer, body, bagian visual,
   kemudian extension Helpers dan Actions. Nama callback menyatakan aksinya.
5. Tests mengikuti pemilik dan jenis perilaku yang diuji. Test yang meliputi beberapa
   jenis file, seperti registrasi dan pemakaian font, tetap di root fungsi tersebut.
   Helper test lintas suite di `Tests/<Package>Tests/Support`.
6. Setelah menambah/memindahkan file, jalankan `Scripts/check_style.sh` dan test yang sesuai.
   Pastikan resource dan test tetap ditemukan.

Pengelompokan folder tidak menambah object, subscription, dependency, atau layer
runtime. Parsing tetap saat data masuk, draft tetap lokal di composer, dan table
memakai ID stabil. Ini bukan benchmark performa; ukur lagi ketika flow baru
memperkenalkan state/proses. Service tidak dimulai dari body/onAppear sel, dan
ketikan form intent harus diamati oleh row pemiliknya.
