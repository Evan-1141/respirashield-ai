$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$output = Join-Path $root 'docs\NASKAH_PRESENTASI_RESPIRASHIELD_AI.docx'
$work = Join-Path ([System.IO.Path]::GetTempPath()) ('respirashield-docx-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $work '_rels') -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $work 'word\_rels') -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $work 'word') -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $work 'docProps') -Force | Out-Null

function Escape-Xml([string]$value) {
    return [System.Security.SecurityElement]::Escape($value)
}

function Run-Text([string]$text, [bool]$bold = $false) {
    $safe = Escape-Xml $text
    $runProps = if ($bold) { '<w:rPr><w:b/></w:rPr>' } else { '' }
    return "<w:r><w:rPr><w:lang w:val='id-ID'/></w:rPr>$runProps<w:t xml:space='preserve'>$safe</w:t></w:r>"
}

function Paragraph([string]$text = '', [string]$style = 'Normal', [bool]$bold = $false) {
    return "<w:p><w:pPr><w:pStyle w:val='$style'/></w:pPr>$(Run-Text $text $bold)</w:p>"
}

function Bullet([string]$text, [int]$level = 0) {
    return "<w:p><w:pPr><w:pStyle w:val='ListBullet'/><w:ilvl w:val='$level'/></w:pPr>$(Run-Text $text)</w:p>"
}

function Numbered([string]$text) {
    return "<w:p><w:pPr><w:pStyle w:val='ListNumber'/></w:pPr>$(Run-Text $text)</w:p>"
}

function Label-Paragraph([string]$label, [string]$text) {
    return "<w:p><w:pPr><w:pStyle w:val='Normal'/></w:pPr>$(Run-Text $label $true)$(Run-Text (' ' + $text))</w:p>"
}

function Page-Break() { return '<w:p><w:r><w:br w:type="page"/></w:r></w:p>' }

function Table([object[][]]$rows, [int[]]$widths = @()) {
    $xml = "<w:tbl><w:tblPr><w:tblStyle w:val='LightShading-Accent1'/><w:tblW w:w='0' w:type='auto'/><w:tblBorders><w:top w:val='single' w:sz='4' w:color='B7C9D6'/><w:left w:val='single' w:sz='4' w:color='B7C9D6'/><w:bottom w:val='single' w:sz='4' w:color='B7C9D6'/><w:right w:val='single' w:sz='4' w:color='B7C9D6'/><w:insideH w:val='single' w:sz='4' w:color='D9E4EA'/><w:insideV w:val='single' w:sz='4' w:color='D9E4EA'/></w:tblBorders></w:tblPr>"
    foreach ($rowIndex in 0..($rows.Count - 1)) {
        $xml += '<w:tr>'
        $row = $rows[$rowIndex]
        for ($i = 0; $i -lt $row.Count; $i++) {
            $cellText = Escape-Xml ([string]$row[$i])
            $isHeader = $rowIndex -eq 0
            $shade = if ($isHeader) { '<w:shd w:fill="1F5E78"/><w:color w:val="FFFFFF"/>' } else { '' }
            $weight = if ($isHeader) { '<w:b/>' } else { '' }
            $xml += "<w:tc><w:tcPr>$shade<w:tcMar><w:top w:w='90' w:type='dxa'/><w:left w:w='110' w:type='dxa'/><w:bottom w:w='90' w:type='dxa'/><w:right w:w='110' w:type='dxa'/></w:tcMar></w:tcPr><w:p><w:r><w:rPr>$weight</w:rPr><w:t xml:space='preserve'>$cellText</w:t></w:r></w:p></w:tc>"
        }
        $xml += '</w:tr>'
    }
    return $xml + '</w:tbl>'
}

$body = @()
$body += "<w:p><w:pPr><w:pStyle w:val='Title'/><w:jc w:val='center'/></w:pPr>$(Run-Text 'NASKAH PRESENTASI' $true)</w:p>"
$body += "<w:p><w:pPr><w:pStyle w:val='Subtitle'/><w:jc w:val='center'/></w:pPr>$(Run-Text 'RespiraShield AI')</w:p>"
$body += "<w:p><w:pPr><w:jc w:val='center'/></w:pPr>$(Run-Text 'Sistem skrining risiko gangguan pernapasan berbasis kualitas udara dan Machine Learning')</w:p>"
$body += "<w:p><w:pPr><w:jc w:val='center'/></w:pPr>$(Run-Text 'Naskah demo mencakup seluruh fitur aplikasi selain login')</w:p>"
$body += '<w:p><w:pPr><w:spacing w:after="240"/></w:pPr></w:p>'
$body += Table @(
    @('Informasi presentasi', 'Isi'),
    @('Durasi ideal', '10–15 menit'),
    @('Gaya penyampaian', 'Demo langsung, komunikatif, berbasis masalah'),
    @('Target audiens', 'Dosen, penguji, calon pengguna, dan tim teknis'),
    @('Catatan penting', 'Hasil aplikasi adalah skrining awal, bukan diagnosis medis')
)
$body += Page-Break

$body += Paragraph 'PANDUAN PEMAKAIAN NASKAH' 'Heading1'
$body += Paragraph 'Gunakan teks “Narasi” sebagai kalimat yang dibacakan. Bagian “Aksi demo” adalah langkah yang dilakukan di layar. Teks dalam kurung siku dapat diganti sesuai nama presenter atau konteks kelas.'
$body += Bullet 'Naskah ini tidak membahas alur login sesuai permintaan.'
$body += Bullet 'Untuk demo tanpa sensor, siapkan backend FastAPI di port 8000 dan frontend Next.js di port 3000.'
$body += Bullet 'Gunakan preset simulasi agar demo tetap berjalan walaupun tidak ada perangkat sensor fisik.'
$body += Page-Break

$body += Paragraph '1. PEMBUKAAN — ±45 DETIK' 'Heading1'
$body += Label-Paragraph 'Narasi pembuka:' 'Selamat pagi/siang. Pada kesempatan ini saya akan mempresentasikan RespiraShield AI, yaitu aplikasi untuk membantu melakukan skrining awal risiko gangguan pernapasan berdasarkan kualitas udara dan karakteristik pengguna.'
$body += Label-Paragraph 'Narasi tujuan:' 'Aplikasi ini dirancang untuk menjawab satu kebutuhan praktis: bagaimana seseorang dapat memahami risiko paparan udara dan mengambil keputusan yang lebih aman, bahkan ketika belum memiliki sensor fisik sendiri.'
$body += Label-Paragraph 'Narasi batasan:' 'RespiraShield AI bukan alat diagnosis. Sistem ini memberikan klasifikasi risiko awal dan rekomendasi umum. Untuk kondisi medis atau gejala serius, pengguna tetap harus berkonsultasi dengan tenaga kesehatan.'

$body += Paragraph '2. MASALAH DAN SOLUSI — ±1 MENIT' 'Heading1'
$body += Paragraph 'Masalah yang diangkat:' 'Heading2'
$body += Bullet 'Data kualitas udara sering sulit dipahami oleh pengguna umum.'
$body += Bullet 'Tidak semua orang memiliki perangkat IoT atau sensor kualitas udara.'
$body += Bullet 'Prediksi AI sering terasa seperti “kotak hitam” karena alasan di balik hasil tidak ditampilkan.'
$body += Paragraph 'Solusi RespiraShield AI:' 'Heading2'
$body += Bullet 'Menggabungkan fitur polutan, kondisi lingkungan, dan profil pengguna ke dalam model klasifikasi risiko.'
$body += Bullet 'Menyediakan mode manual, simulasi, dan data publik sehingga aplikasi tetap dapat digunakan tanpa sensor.'
$body += Bullet 'Menjelaskan faktor yang memengaruhi prediksi, menampilkan confidence, rekomendasi, simulasi what-if, dan forecast.'

$body += Paragraph '3. GAMBARAN ARSITEKTUR — ±1 MENIT' 'Heading1'
$body += Table @(
    @('Komponen', 'Peran dalam aplikasi'),
    @('Frontend Next.js', 'Antarmuka dashboard, form prediksi, visualisasi, histori, dan laboratorium model.'),
    @('Backend FastAPI', 'Menerima input, menjalankan model, menyimpan histori, dan menyediakan endpoint AI.'),
    @('Model ML', 'Pipeline Logistic Regression dengan StandardScaler untuk klasifikasi rendah, sedang, atau tinggi.'),
    @('SQLite / database', 'Menyimpan histori prediksi, pembacaan sensor, perangkat, dan profil.'),
    @('Sumber data', 'Input manual, preset simulasi, IoT jika tersedia, dan kualitas udara publik Open-Meteo.')
)
$body += Label-Paragraph 'Narasi:' 'Arsitektur dipisahkan antara frontend dan backend. Dengan pemisahan ini, antarmuka dapat berkembang tanpa mengubah logika prediksi, sedangkan backend dapat melayani dashboard maupun integrasi perangkat.'

$body += Page-Break
$body += Paragraph '4. DASHBOARD RINGKASAN — ±45 DETIK' 'Heading1'
$body += Label-Paragraph 'Aksi demo:' 'Buka menu Dashboard dan tunjukkan kartu status sistem, ringkasan kualitas udara, status perangkat, serta akses cepat ke modul prediksi dan monitoring.'
$body += Label-Paragraph 'Narasi:' 'Dashboard menjadi titik awal untuk melihat kondisi sistem secara ringkas. Pengguna dapat mengetahui apakah perangkat fisik sedang online, apakah ada data terbaru, dan modul mana yang perlu dibuka untuk analisis lebih lanjut.'
$body += Bullet 'Tunjukkan bahwa status perangkat fisik dibedakan dari data simulasi.'
$body += Bullet 'Jelaskan bahwa dashboard tidak mengarang status online ketika tidak ada heartbeat IoT aktual.'

$body += Paragraph '5. MONITORING KUALITAS UDARA — ±1 MENIT' 'Heading1'
$body += Label-Paragraph 'Aksi demo:' 'Buka Monitoring Udara. Tunjukkan kartu PM2.5, PM10, CO, NO₂, SO₂, O₃, suhu, kelembapan, serta tren historis jika tersedia.'
$body += Label-Paragraph 'Narasi:' 'Modul monitoring menampilkan parameter utama yang digunakan oleh model. Nilai-nilai ini membantu pengguna memahami konteks sebelum menjalankan prediksi.'
$body += Label-Paragraph 'Saat tidak ada sensor:' 'Karena perangkat sensor tidak wajib tersedia, saya dapat berpindah ke halaman Prediksi dan memakai preset simulasi atau data publik. Dengan begitu, fitur AI tetap dapat didemonstrasikan tanpa mengklaim bahwa data tersebut berasal dari sensor fisik.'

$body += Paragraph '6. ALUR PREDIKSI TANPA SENSOR — ±2 MENIT' 'Heading1'
$body += Label-Paragraph 'Aksi demo 1:' 'Buka Prediksi Risiko dan tunjukkan bagian Mode tanpa sensor fisik.'
$body += Label-Paragraph 'Narasi:' 'Di sini tersedia tiga pilihan sumber data. Manual digunakan ketika pengguna ingin memasukkan nilai sendiri. Simulasi menyediakan preset udara relatif bersih, perkotaan, dan polusi tinggi. Data publik mengambil pembacaan kualitas udara berdasarkan koordinat browser.'
$body += Label-Paragraph 'Aksi demo 2:' 'Pilih preset Perkotaan. Isi data personal seperti usia, riwayat asma, status merokok, dan durasi paparan outdoor. Lalu klik Tentukan Risiko Pernapasan.'
$body += Label-Paragraph 'Narasi:' 'Model menerima dua belas fitur: delapan parameter lingkungan dan empat karakteristik pengguna. Data yang dipakai untuk prediksi tidak hanya PM2.5, tetapi juga PM10, gas, suhu, kelembapan, usia, asma, merokok, dan paparan outdoor.'
$body += Bullet 'Data publik diberi label sebagai sumber eksternal; suhu dan kelembapan menggunakan baseline aman ketika endpoint kualitas udara tidak menyediakannya.'
$body += Bullet 'Preset simulasi bersifat edukatif dan tidak boleh dianggap sebagai hasil pengukuran lapangan.'

$body += Paragraph '7. HASIL PREDIKSI DAN EXPLAINABLE AI — ±1,5 MENIT' 'Heading1'
$body += Label-Paragraph 'Aksi demo:' 'Setelah hasil muncul, tunjukkan badge risiko, distribusi probabilitas rendah/sedang/tinggi, confidence, kualitas data, dan tiga faktor utama.'
$body += Label-Paragraph 'Narasi:' 'Hasil utama ditampilkan sebagai risiko rendah, sedang, atau tinggi. Di bawahnya, distribusi probabilitas memperlihatkan bagaimana model membandingkan tiga kelas tersebut. Confidence adalah probabilitas keluaran model, bukan kepastian medis.'
$body += Label-Paragraph 'Narasi explainability:' 'Bagian Mengapa model memilih hasil ini menampilkan faktor dengan kontribusi terbesar. Arah menaikkan atau menurunkan menunjukkan pengaruh relatif fitur terhadap kelas yang dipilih. Penjelasan ini membantu pengguna memahami keputusan model, tetapi bukan hubungan sebab-akibat medis.'
$body += Label-Paragraph 'Narasi kualitas data:' 'Kualitas data memisahkan kelengkapan input dari sumbernya. Input simulasi diberi penilaian berbeda dari input manual atau data publik agar konteks hasil tetap transparan.'

$body += Paragraph '8. REKOMENDASI PERSONAL — ±45 DETIK' 'Heading1'
$body += Label-Paragraph 'Aksi demo:' 'Tunjukkan kartu rekomendasi personal di bawah penjelasan model.'
$body += Label-Paragraph 'Narasi:' 'Rekomendasi disesuaikan dengan kelas risiko dan kondisi input. Contohnya adalah mengurangi paparan luar ruang, memantau perubahan udara, menghindari asap rokok, menjaga ventilasi, dan mengikuti rencana pribadi dari tenaga kesehatan bagi pengguna dengan riwayat asma.'
$body += Paragraph 'Rekomendasi tidak menggantikan konsultasi medis dan tidak memberikan resep atau diagnosis.' 'Quote'

$body += Page-Break
$body += Paragraph '9. WHAT-IF SIMULATOR — ±1 MENIT' 'Heading1'
$body += Label-Paragraph 'Aksi demo:' 'Klik Jalankan simulasi pada bagian What-if simulator.'
$body += Label-Paragraph 'Narasi:' 'Fitur what-if membantu menjawab pertanyaan “apa yang terjadi jika kondisi berubah?”. Sistem menguji beberapa skenario tanpa menyimpan prediksi tambahan ke riwayat. Contoh yang tersedia adalah PM2.5 turun 30 persen, paparan outdoor berkurang 50 persen, atau beberapa polutan utama turun bersamaan.'
$body += Label-Paragraph 'Interpretasi:' 'Saya membandingkan kelas risiko, skor prediksi, dan delta skor terhadap kondisi awal. Fitur ini berguna untuk edukasi dan perencanaan, bukan jaminan bahwa perubahan input akan menghasilkan perubahan klinis yang sama.'

$body += Paragraph '10. FORECAST RISIKO 24 JAM / 7 HARI — ±1 MENIT' 'Heading1'
$body += Label-Paragraph 'Aksi demo:' 'Klik Tampilkan forecast, kemudian coba pilihan 24 jam dan 7 hari.'
$body += Label-Paragraph 'Narasi:' 'Forecast memproyeksikan pola risiko per jam menggunakan variasi periodik pada nilai lingkungan. Grafik batang membantu menemukan waktu dengan confidence tertinggi dan memperlihatkan perubahan kelas risiko dari waktu ke waktu.'
$body += Label-Paragraph 'Batasan:' 'Forecast ini adalah simulasi berbasis pola, bukan prakiraan cuaca resmi dan bukan pembacaan sensor masa depan. Nilainya digunakan untuk menjelaskan kemampuan analitik model.'

$body += Paragraph '11. RIWAYAT PREDIKSI — ±45 DETIK' 'Heading1'
$body += Label-Paragraph 'Aksi demo:' 'Buka menu Riwayat dan pilih salah satu prediksi untuk melihat detail.'
$body += Label-Paragraph 'Narasi:' 'Setiap prediksi utama disimpan bersama kelas risiko, probabilitas, waktu, data personal, dan ringkasan kualitas udara. Riwayat membantu pengguna membandingkan kondisi antarwaktu dan meninjau kembali keputusan yang pernah dibuat.'
$body += Bullet 'What-if dan forecast tidak menambah noise ke histori utama.'
$body += Bullet 'Riwayat dapat menjadi dasar evaluasi penggunaan aplikasi, bukan rekam medis.'

$body += Paragraph '12. PERANGKAT DAN INTEGRASI IoT — ±1 MENIT' 'Heading1'
$body += Label-Paragraph 'Aksi demo:' 'Buka Perangkat IoT. Tunjukkan status online/offline, heartbeat, waktu komunikasi terakhir, firmware, sinyal, dan sensor yang tersedia.'
$body += Label-Paragraph 'Narasi:' 'Jika ESP32 tersedia, backend menerima telemetry dan heartbeat dengan token perangkat. Sistem membedakan data IoT fisik dari simulasi agar status online tidak keliru. Jika sensor belum ada, modul ini tetap dapat ditunjukkan sebagai kesiapan integrasi, sementara prediksi dijalankan menggunakan sumber manual, simulasi, atau publik.'

$body += Paragraph '13. LABORATORIUM MODEL — ±1 MENIT' 'Heading1'
$body += Label-Paragraph 'Aksi demo:' 'Buka Laboratorium Model.'
$body += Label-Paragraph 'Narasi:' 'Halaman ini membandingkan Logistic Regression, Random Forest, Decision Tree, KNN, dan Naive Bayes menggunakan cross-validation lima fold. Metrik yang ditampilkan adalah accuracy, F1 macro, dan precision macro.'
$body += Label-Paragraph 'Penekanan ilmiah:' 'Benchmark menggunakan data sintetis untuk membandingkan pipeline, bukan untuk mengklaim akurasi klinis. Untuk penggunaan nyata, model harus divalidasi menggunakan dataset representatif, evaluasi bias, kalibrasi probabilitas, dan persetujuan proses yang sesuai.'

$body += Paragraph '14. PROFIL DAN PERSONALISASI — ±30 DETIK' 'Heading1'
$body += Label-Paragraph 'Aksi demo:' 'Buka halaman Profil dan tunjukkan field nama, usia, riwayat asma, status merokok, dan paparan outdoor.'
$body += Label-Paragraph 'Narasi:' 'Profil menyimpan karakteristik yang berulang dipakai pada prediksi sehingga pengguna tidak perlu mengisinya dari awal setiap kali. Nilai ini tetap dapat dikoreksi sebelum prediksi agar hasil sesuai kondisi terbaru.'

$body += Page-Break
$body += Paragraph '15. KEUNGGULAN DAN INOVASI — ±1 MENIT' 'Heading1'
$body += Table @(
    @('Aspek', 'Nilai inovasi'),
    @('Aksesibilitas', 'Fitur AI tetap dapat dicoba tanpa membeli sensor fisik.'),
    @('Transparansi', 'Model menampilkan probabilitas, confidence, kualitas data, dan faktor kontribusi.'),
    @('Eksplorasi keputusan', 'What-if menunjukkan dampak relatif perubahan input.'),
    @('Perencanaan', 'Forecast membantu simulasi pola risiko per jam.'),
    @('Kesiapan integrasi', 'Backend sudah menyediakan telemetry, heartbeat, histori, dan endpoint perangkat.'),
    @('Literasi model', 'Laboratorium model memperlihatkan perbandingan beberapa algoritma.')
)

$body += Paragraph '16. BATASAN DAN ETIKA PENGGUNAAN — ±45 DETIK' 'Heading1'
$body += Bullet 'Model adalah alat skrining awal, bukan diagnosis.'
$body += Bullet 'Data simulasi dan forecast tidak boleh disamakan dengan pengukuran sensor.'
$body += Bullet 'Data publik bergantung pada ketersediaan API dan resolusi lokasi.'
$body += Bullet 'Confidence model belum dikalibrasi sebagai probabilitas klinis.'
$body += Bullet 'Keputusan kesehatan tetap harus mempertimbangkan gejala, pemeriksaan, dan arahan tenaga kesehatan.'
$body += Label-Paragraph 'Narasi:' 'Dengan menyampaikan batasan ini, aplikasi tidak hanya terlihat inovatif, tetapi juga bertanggung jawab dan jujur terhadap kemampuan teknologinya.'

$body += Paragraph '17. URUTAN DEMO YANG DISARANKAN — 5–7 MENIT' 'Heading1'
$body += Table @(
    @('Urutan', 'Aksi di layar', 'Pesan yang disampaikan'),
    @('1', 'Dashboard', 'Ringkasan sistem dan navigasi modul.'),
    @('2', 'Monitoring Udara', 'Parameter yang menjadi dasar analisis.'),
    @('3', 'Prediksi → preset Perkotaan', 'AI dapat digunakan tanpa sensor fisik.'),
    @('4', 'Hasil prediksi', 'Risiko, probabilitas, confidence, dan kualitas data.'),
    @('5', 'Explainability + rekomendasi', 'Hasil dapat dipahami dan ditindaklanjuti secara aman.'),
    @('6', 'What-if', 'Eksperimen perubahan input tanpa merusak histori.'),
    @('7', 'Forecast', 'Simulasi pola risiko 24 jam atau 7 hari.'),
    @('8', 'Riwayat + Perangkat', 'Audit prediksi dan kesiapan IoT.'),
    @('9', 'Laboratorium Model', 'Perbandingan algoritma secara transparan.')
)

$body += Paragraph '18. PENUTUP — ±30 DETIK' 'Heading1'
$body += Label-Paragraph 'Narasi penutup:' 'Kesimpulannya, RespiraShield AI tidak hanya menampilkan satu label risiko. Aplikasi ini menyediakan alur lengkap dari data lingkungan, klasifikasi AI, penjelasan keputusan, rekomendasi, simulasi what-if, forecast, histori, hingga kesiapan integrasi IoT.'
$body += Label-Paragraph 'Kalimat terakhir:' 'Inovasi utama RespiraShield AI adalah membuat analitik kualitas udara dan Machine Learning tetap dapat dipahami serta dicoba, meskipun pengguna belum memiliki sensor fisik. Terima kasih.'

$body += Page-Break
$body += Paragraph 'LAMPIRAN: RINGKASAN ENDPOINT AI' 'Heading1'
$body += Table @(
    @('Endpoint', 'Kegunaan demo'),
    @('POST /predict', 'Prediksi utama dan hasil explainable AI.'),
    @('POST /predict/what-if', 'Membandingkan beberapa perubahan skenario.'),
    @('POST /predict/forecast', 'Forecast simulasi 24 jam atau 168 jam.'),
    @('GET /environment/public', 'Mengambil parameter kualitas udara berdasarkan koordinat.'),
    @('GET /model/benchmark', 'Benchmark lima algoritma pada data sintetis.'),
    @('GET /sensor/latest', 'Membaca kondisi sensor terbaru jika tersedia.'),
    @('GET /sensor/history', 'Membaca tren historis sensor.'),
    @('GET /devices/{device_id}', 'Melihat status perangkat dan komunikasi.')
)
$body += Paragraph 'Checklist sebelum presentasi' 'Heading2'
$body += Bullet 'Backend merespons http://127.0.0.1:8000/health.'
$body += Bullet 'Frontend dapat dibuka di http://localhost:3000.'
$body += Bullet 'Preset simulasi siap dipilih pada halaman Prediksi.'
$body += Bullet 'Jelaskan bahwa login tidak termasuk dalam naskah ini.'
$body += Bullet 'Tekankan disclaimer bukan diagnosis medis.'

$documentXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>$($body -join '')<w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1080" w:right="1080" w:bottom="1080" w:left="1080"/><w:cols w:num="1"/></w:sectPr></w:body></w:document>
"@

$stylesXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:docDefaults><w:rPrDefault><w:rPr><w:fonts w:ascii="Aptos" w:hAnsi="Aptos"/><w:sz w:val="22"/><w:lang w:val="id-ID"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after="120" w:line="276"/></w:pPr></w:pPrDefault></w:docDefaults>
  <w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:rPr><w:fonts w:ascii="Aptos" w:hAnsi="Aptos"/><w:sz w:val="22"/></w:rPr></w:style>
  <w:style w:type="paragraph" w:styleId="Title"><w:name w:val="Title"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:before="240" w:after="180"/></w:pPr><w:rPr><w:fonts w:ascii="Aptos Display" w:hAnsi="Aptos Display"/><w:color w:val="1F5E78"/><w:sz w:val="44"/><w:b/></w:rPr></w:style>
  <w:style w:type="paragraph" w:styleId="Subtitle"><w:name w:val="Subtitle"/><w:basedOn w:val="Normal"/><w:rPr><w:color w:val="4F6B7A"/><w:sz w:val="28"/></w:rPr></w:style>
  <w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:pPr><w:keepNext/><w:spacing w:before="280" w:after="120"/></w:pPr><w:rPr><w:color w:val="1F5E78"/><w:sz w:val="30"/><w:b/></w:rPr></w:style>
  <w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/><w:pPr><w:keepNext/><w:spacing w:before="180" w:after="80"/></w:pPr><w:rPr><w:color w:val="2C7896"/><w:sz w:val="24"/><w:b/></w:rPr></w:style>
  <w:style w:type="paragraph" w:styleId="Quote"><w:name w:val="Quote"/><w:basedOn w:val="Normal"/><w:pPr><w:ind w:left="500" w:right="500"/><w:spacing w:before="120" w:after="160"/></w:pPr><w:rPr><w:color w:val="4F6B7A"/><w:i/></w:rPr></w:style>
  <w:style w:type="paragraph" w:styleId="ListBullet"><w:name w:val="List Bullet"/><w:basedOn w:val="Normal"/><w:pPr><w:ind w:left="560" w:hanging="280"/><w:numPr><w:ilvl w:val="0"/><w:numId w:val="1"/></w:numPr></w:pPr></w:style>
  <w:style w:type="paragraph" w:styleId="ListNumber"><w:name w:val="List Number"/><w:basedOn w:val="Normal"/><w:pPr><w:ind w:left="560" w:hanging="280"/><w:numPr><w:ilvl w:val="0"/><w:numId w:val="2"/></w:numPr></w:pPr></w:style>
</w:styles>
'@

$contentTypes = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/><Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/><Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/></Types>
'@

$rootRels = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/><Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/></Relationships>
'@

$documentRels = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>
'@

$core = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?><cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/"><dc:title>Naskah Presentasi RespiraShield AI</dc:title><dc:subject>Skrip presentasi aplikasi RespiraShield AI</dc:subject><dc:creator>RespiraShield AI</dc:creator><cp:lastModifiedBy>RespiraShield AI</cp:lastModifiedBy><dcterms:created xsi:type="dcterms:W3CDTF" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">2026-11-26T00:00:00Z</dcterms:created></cp:coreProperties>
'@

$app = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties"><Application>RespiraShield AI</Application><DocSecurity>0</DocSecurity><ScaleCrop>false</ScaleCrop><HeadingPairs><vt:vector xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes" size="2" baseType="variant"><vt:variant><vt:lpstr>Title</vt:lpstr></vt:variant><vt:variant><vt:i4>1</vt:i4></vt:variant></vt:vector></HeadingPairs><TitlesOfParts><vt:vector xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes" size="1" baseType="lpstr"><vt:lpstr>Document</vt:lpstr></vt:vector></TitlesOfParts></Properties>
'@

Set-Content -LiteralPath (Join-Path $work '[Content_Types].xml') -Value $contentTypes -Encoding utf8
Set-Content -LiteralPath (Join-Path $work '_rels\.rels') -Value $rootRels -Encoding utf8
Set-Content -LiteralPath (Join-Path $work 'word\document.xml') -Value $documentXml -Encoding utf8
Set-Content -LiteralPath (Join-Path $work 'word\styles.xml') -Value $stylesXml -Encoding utf8
Set-Content -LiteralPath (Join-Path $work 'word\_rels\document.xml.rels') -Value $documentRels -Encoding utf8
Set-Content -LiteralPath (Join-Path $work 'docProps\core.xml') -Value $core -Encoding utf8
Set-Content -LiteralPath (Join-Path $work 'docProps\app.xml') -Value $app -Encoding utf8

if (Test-Path $output) { Remove-Item -LiteralPath $output -Force }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($work, $output)
Remove-Item -LiteralPath $work -Recurse -Force
Write-Output $output
