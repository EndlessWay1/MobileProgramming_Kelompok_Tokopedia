import ItemsModel from '../../../models/items-schema.js';

const itemsData = [
  {
    title: 'Trail Running Shoe',
    description: 'Lightweight mesh upper with a grippy outsole for wet trails.',
    price: 890,
    rating: 5,
    stock: 42,
    brand: 'Northpeak',
    category: 'footwear',
    sku: 'TRS-0042',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/trail-running-shoe1.jpg',
    images: [
      'https://trail-running-shoe.hostmora.app/Trail Running Shoe2.jpeg',
      'https://trail-running-shoe.hostmora.app/trail-running-shoe1.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=12lNTPoqxdepqrYepfuj5VToU4h7HvdmM&export=download',
  },
  {
    title: 'Urban Running Sneakers',
    description:
      'Comfortable everyday sneakers with breathable fabric and cushioned soles.',
    price: 750,
    rating: 4.5,
    stock: 28,
    brand: 'Northpeak',
    category: 'footwear',
    sku: 'URS-0028',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/urban-running-sneakers-2.webp',
    images: [
      'https://trail-running-shoe.hostmora.app/urban-running-sneakers-2.webp',
      'https://trail-running-shoe.hostmora.app/urban-running-sneakers.webp',
    ],
    video:
      'https://drive.google.com/uc?id=1hCIrRa5L3z-BRxSuEYHFyiiv6fOQCyDy&export=download',
  },
  {
    title: 'Classic Leather Backpack',
    description:
      'Premium leather backpack with multiple compartments for daily essentials.',
    price: 1200,
    rating: 4.8,
    stock: 15,
    brand: 'UrbanCraft',
    category: 'bags',
    sku: 'CLB-0015',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/classic-leather-backpack1.webp',
    images: [
      'https://trail-running-shoe.hostmora.app/classic-leather-backpack1.webp',
      'https://trail-running-shoe.hostmora.app/urban-running-sneakers-2.webp',
    ],
    video:
      'https://drive.google.com/uc?id=1V6SOn8lzWSSRvTdgDVq74PoYdoHQTx8D&export=download',
  },
  {
    title: 'Wireless Bluetooth Headphones',
    description:
      'Noise-isolating wireless headphones with long battery life and deep bass.',
    price: 250,
    rating: 4.7,
    stock: 35,
    brand: 'Soundwave',
    category: 'electronics',
    sku: 'WBH-0035',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/wireless-bluetooth-headphones1.jpeg',
    images: [
      'https://trail-running-shoe.hostmora.app/wireless-bluetooth-headphones1.jpeg',
      'https://trail-running-shoe.hostmora.app/wireless-bluetooth-headphones2.jpeg',
    ],
    video:
      'https://drive.google.com/uc?id=1ZVqijqm6boNY2rI2WLRVVGoBF4NfKlCv&export=download',
  },
  {
    title: 'Minimalist Wrist Watch',
    description:
      'Elegant minimalist watch featuring a stainless steel case and leather strap.',
    price: 300,
    rating: 4.9,
    stock: 12,
    brand: 'Chronos',
    category: 'accessories',
    sku: 'MWW-0012',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/minimalist-wrist-watch1.jpg',
    images: [
      'https://trail-running-shoe.hostmora.app/minimalist-wrist-watch1.jpg',
      'https://trail-running-shoe.hostmora.app/minimalist-wrist-watch2.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=1ZxRyMuNsTEoNUmfGfm0abRnMx870rTmD&export=download',
  },
  {
    title: 'Cotton Oversized T-Shirt',
    description:
      'Soft premium cotton oversized t-shirt suitable for casual everyday wear.',
    price: 290,
    rating: 4.3,
    stock: 65,
    brand: 'BasicWear',
    category: 'clothing',
    sku: 'COT-0065',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/cotton-oversized-t-shirt1.jpeg',
    images: [
      'https://trail-running-shoe.hostmora.app/cotton-oversized-t-shirt1.jpeg',
      'https://trail-running-shoe.hostmora.app/cotton-oversized-t-shirt2.jpeg',
    ],
    video:
      'https://drive.google.com/uc?id=1ZmpXymc_stUlPX4YmGXktQJ4xBtMViTQ&export=download',
  },
  {
    title: 'Polarized Sports Sunglasses',
    description:
      'Lightweight polarized sunglasses offering UV protection for outdoor activities.',
    price: 459,
    rating: 4.6,
    stock: 0,
    brand: 'VisionPro',
    category: 'accessories',
    sku: 'PSS-0000',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/polarized-sports-sunglasses1.jpeg',
    images: [
      'https://trail-running-shoe.hostmora.app/polarized-sports-sunglasses1.jpeg',
      'https://trail-running-shoe.hostmora.app/polarized-sports-sunglasses2.jpeg',
      'https://trail-running-shoe.hostmora.app/polarized-sports-sunglasses3.jpeg',
      'https://trail-running-shoe.hostmora.app/polarized-sports-sunglasses4.jpeg',
    ],
    video:
      'https://drive.google.com/uc?id=1oh_PDZ63_UtEtmWAg6fNieJ-0BXIiUul&export=download',
  },
  {
    title: 'Portable Power Bank',
    description:
      'Compact 20000mAh power bank with fast charging and dual USB output.',
    price: 200,
    rating: 4.4,
    stock: 50,
    brand: 'VoltTech',
    category: 'electronics',
    sku: 'PPB-0050',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/portable-power-bank1.jpeg',
    images: [
      'https://trail-running-shoe.hostmora.app/portable-power-bank1.jpeg',
      'https://trail-running-shoe.hostmora.app/portable-power-bank2.jpeg',
    ],
    video:
      'https://drive.google.com/uc?id=1kKG9rql8PV5dtaRxYTdUUmd50IF8NEUK&export=download',
  },
  {
    title: 'Dark Secret EDP 15ML',
    description:
      'Mykonos Dark Secret adalah parfum unisex berkarakter manis hangat dengan perpaduan aroma black cherry, rempah kayu manis, praline, serta amber dan kayu-kayuan yang memberi kesan misterius sekaligus elegan.',
    price: 100,
    rating: 4.9,
    stock: 50,
    brand: 'MYKONOS',
    category: 'cosmetics',
    sku: 'DS-50',
    thumbnail:
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795164175/mykonos1.webp',
    images: [
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795164175/mykonos1.webp',
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795164187/mykonos2.webp',
    ],
    video:
      'https://drive.google.com/uc?id=1r1zIwwmi27638g64AR4sKmfEKOHi-jiz&export=download',
  },
  {
    title: 'Kipas Turbo GFS001',
    description:
      'Kipas angin turbo portabel berkecepatan tinggi dengan 100 tingkat pengaturan angin, layar LED digital, dan motor senyap yang praktis untuk dibawa bepergian maupun diletakkan di meja.',
    price: 149,
    rating: 4.8,
    stock: 75,
    brand: 'Goojodoq',
    category: 'electronics',
    sku: 'KTG-75',
    thumbnail:
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795164154/goojodoq1.webp',
    images: [
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795164154/goojodoq1.webp',
      'https://res.cloudinary.com/gsf35r1h/image/upload/f_auto,q_auto/goojodoq2',
    ],
    video:
      'https://drive.google.com/uc?id=19-abpEoZBm-DzdbjYJ2CxtRd1a0VxMks&export=download',
  },
  {
    title: 'Spray Plaster',
    description:
      'Hansaplast Spray Plaster adalah plester semprot cepat kering yang membentuk lapisan tipis transparan, fleksibel, dan tahan air untuk melindungi luka ringan seperti goresan dan lecet.',
    price: 152,
    rating: 4.9,
    stock: 63,
    brand: 'Hansaplast',
    category: 'health',
    sku: 'SP-63',
    thumbnail:
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795164270/images.jpg',
    images: [
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795164270/images.jpg',
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795164224/hansaplast1.avif',
    ],
    video:
      'https://drive.google.com/uc?id=1yUmOZkngwp03FvDU1C5UNq6s5V6jrJ3l&export=download',
  },
  {
    title: 'Pikachu and Poke Ball',
    description:
      'LEGO Pokémon Pikachu and Poké Ball adalah set rakitan pajangan berisi 2.050 keping yang menghadirkan figur Pikachu berpose dinamis bersama replika Poké Ball ikonik.',
    price: 3831,
    rating: 4.5,
    stock: 40,
    brand: 'Lego',
    category: 'toys',
    sku: 'PPB-40',
    thumbnail:
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795353937/Screenshot_2026-11-22_202455.png',
    images: [
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795353936/Screenshot_2026-11-22_202445.png',
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795353937/Screenshot_2026-11-22_202455.png',
    ],
    video:
      'https://drive.google.com/uc?id=1fWlZMcvBC0owcFP1Pmi7un_56hRIlmmn&export=download',
  },
  {
    title: 'Mood Glowy Tint',
    description:
      'Peripera Ink Mood Glowy Tint adalah lip tint bertekstur ringan yang melembapkan dan memberikan kilau glossy alami tanpa rasa lengket.',
    price: 221,
    rating: 4.7,
    stock: 55,
    brand: 'Peripera',
    category: 'cosmetics',
    sku: 'MGT-55',
    thumbnail:
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795358152/id-11134207-8224y-mkdcdcz27h1j1e.jpg',
    images: [
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795358152/id-11134207-8224y-mkdcdcz27h1j1e.jpg',
      'https://res.cloudinary.com/gsf35r1h/image/upload/v1795358182/s-l1200.png',
    ],
    video:
      'https://drive.google.com/uc?id=1lYmxaBhZqE87fTuX7voeOyPXFo_cQ8tD&export=download',
  },
  {
    title: 'UV Shield Essential Sunscreen Gel SPF 35 PA+++ 40ml',
    description:
      'Sunscreen gel harian kemasan 40ml tanpa white cast dan bebas alkohol. Nyaman dipakai di bawah makeup maupun aktivitas luar ruangan.',
    price: 38,
    rating: 4.8,
    stock: 86,
    brand: 'Wardah',
    category: 'cosmetics',
    sku: 'WRD-UVG-40',
    thumbnail:
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192745/products/uv-1.webp',
    images: [
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192745/products/uv-1.webp',
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192747/products/uv-2.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=15vB26duxF2NWuw0mmR1aMaJ5WOmM1haN&export=download',
  },
  {
    title: 'Bowie WM02 TWS Bluetooth 5.3',
    description:
      'Earbuds TWS ukuran mini dengan tutup case transparan dan koneksi Bluetooth 5.3. Total pemakaian sampai 25 jam bareng charging case, isi ulang pakai kabel Type-C.',
    price: 179,
    discountPercentage: 15,
    rating: 4.8,
    stock: 31,
    brand: 'Baseus',
    category: 'electronics',
    sku: 'BS-WM02-BLK',
    thumbnail:
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192706/products/bowie-1.jpg',
    images: [
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192706/products/bowie-1.jpg',
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192707/products/bowie-2.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=12CySiJtJrNA0pQAWV9ANWHj7G7vNN6jQ&export=download',
  },
  {
    title: 'M331 Silent Plus Wireless Mouse',
    description:
      'Mouse wireless dengan klik senyap buat kerja di kantor atau kafe. Bentuk ergonomis khusus tangan kanan, sudah termasuk receiver USB Nano dan 1 baterai AA di dalam dus.',
    price: 195,
    rating: 4.9,
    stock: 22,
    brand: 'Logitech',
    category: 'electronics',
    sku: 'LGT-M331-SP',
    thumbnail:
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192727/products/m331-1.png',
    images: [
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192727/products/m331-1.png',
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192729/products/m331-2.png',
    ],
    video:
      'https://drive.google.com/uc?id=1JyVIIp2ptMb7YfzzLHQg5_qcATDfbGgr&export=download',
  },
  {
    title: 'Kabel Data USB-C to USB-C 100W 1.5m',
    description:
      'Kabel braided nilon panjang 1,5 meter support PD fast charging sampai 100W (20V/5A). Aman buat ngecas laptop Type-C, tablet, maupun HP, transfer data hingga 480Mbps.',
    price: 79,
    rating: 4.7,
    stock: 58,
    brand: 'Ugreen',
    category: 'electronics',
    sku: 'UGR-CC100-15',
    thumbnail:
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192718/products/kabel-1.png',
    images: [
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192718/products/kabel-1.png',
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192720/products/kabel-2.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=1aquNrC39DriVmG08SAiwPJikhrc0fE-p&export=download',
  },
  {
    title: 'Kaos Polos Heavyweight 24s Putih',
    description:
      'Kaos polos katun combed 24s gramasi agak tebal, potongan regular fit dan kerah rib yang nggak gampang melar setelah dicuci.',
    price: 69,
    rating: 4.6,
    stock: 73,
    brand: 'Aerostreet',
    category: 'clothing',
    sku: 'ARS-HW24-WHT',
    thumbnail:
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192721/products/kaos-1.jpg',
    images: [
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192721/products/kaos-1.jpg',
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192723/products/kaos-2.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=1F3Digax4dU2BihlRrAGQndNJkBXEGzsq&export=download',
  },
  {
    title: 'Diario Lite 19L Daypack Black',
    description:
      'Ransel harian kapasitas 19 liter dari bahan polyester water-repellent. Ada kompartemen laptop sampai 14 inci, dua saku samping buat botol minum, dan saku depan beritsleting.',
    price: 349,
    rating: 4.8,
    stock: 16,
    brand: 'Eiger',
    category: 'bags',
    sku: 'EGR-DR19-BLK',
    thumbnail:
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192709/products/diario-1.jpg',
    images: [
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192709/products/diario-1.jpg',
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192710/products/diario-2.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=1RQ3lSis9FuAxnHYjpSh47f_Af_DWOa04&export=download',
  },
  {
    title: 'Kashiwa Travel Pouch 3L',
    description:
      'Tas selempang ringkas ukuran 3 liter pakai bahan duralite nylon yang ringan dan tahan percikan air. Muat dompet, HP, power bank, sampai paspor saat jalan.',
    price: 139,
    rating: 4.7,
    stock: 38,
    brand: 'Torch',
    category: 'bags',
    sku: 'TRC-KSW-01',
    thumbnail:
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192725/products/kashiwa-1.jpg',
    images: [
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192725/products/kashiwa-1.jpg',
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192726/products/kashiwa-2.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=148HBIjfTJY_mw_bpHwnCuWiAIsNm7JjK&export=download',
  },
  {
    title: 'F-91W-1DG Digital Watch',
    description:
      'Jam tangan digital klasik strap resin hitam, bobotnya cuma 21 gram. Fitur stopwatch 1/100 detik, alarm harian, lampu LED hijau, dan tahan cipratan air.',
    price: 239,
    rating: 4.9,
    stock: 14,
    brand: 'Casio',
    category: 'accessories',
    sku: 'CAS-F91W-1DG',
    thumbnail:
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192713/products/f-91w-1dg-1.jpg',
    images: [
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192713/products/f-91w-1dg-1.jpg',
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192716/products/f-91w-1dg-2.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=12cPAHYWxQAjbTn-QWnwXneDDAnafXAbb&export=download',
  },
  {
    title: 'Metro Mug Tumbler 475ml',
    description:
      'Tumbler stainless steel 304 kapasitas 475ml dinding ganda, bisa tahan panas atau dingin beberapa jam. Tutupnya model swing lock dan bagian bawah ada alas silikon antiselip.',
    price: 249,
    rating: 4.8,
    stock: 29,
    brand: 'LocknLock',
    category: 'home',
    sku: 'LNL-MTR-475',
    thumbnail:
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192731/products/metro-1.jpg',
    images: [
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192731/products/metro-1.jpg',
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192733/products/metro-2.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=1pHg0eI8OSLwEyEABr_kanYm7Xqb34CFB&export=download',
  },
  {
    title: 'Tolak Angin Cair Madu Box 12 Sachet',
    description:
      '1 kotak isi 12 sachet @15ml. Obat herbal terstandar dengan jahe, adas, daun mint, dan madu untuk bantu meredakan gejala masuk angin dan kecapekan.',
    price: 48,
    rating: 5,
    stock: 112,
    brand: 'Sido Muncul',
    category: 'health',
    sku: 'SM-TLK-12S',
    thumbnail:
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192735/products/tolak-1.jpg',
    images: [
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192735/products/tolak-1.jpg',
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192737/products/tolak-2.png',
    ],
    video:
      'https://drive.google.com/uc?id=1emocOqARtLRqGErQiMx0TJ36Mu08-ScW&export=download',
  },
  {
    title: 'UNO Card Classic Original',
    description:
      'Permainan kartu UNO edisi klasik isi 108 kartu lengkap termasuk kartu Wild dan Draw Four. Cocok dimainkan 2-10 orang buat kumpul bareng teman atau keluarga.',
    price: 55,
    rating: 4.7,
    stock: 41,
    brand: 'Mattel',
    category: 'toys',
    sku: 'MTL-UNO-CLS',
    thumbnail:
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192739/products/uno-1.jpg',
    images: [
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192739/products/uno-1.jpg',
      'https://res.cloudinary.com/xeu1nibg/image/upload/v1796192743/products/uno-2.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=1thQ24Zwiqzq1-ePsJhw9IIfV7Sqea3x2&export=download',
  },
  // ===================================================NEW PRODUCT=======================================================
  {
    title: 'Juicy Lasting Tint',
    description:
      'Romand Juicy Lasting Tint adalah lip tint berbasis air dengan hasil akhir juicy dan glossy yang tahan lama, warnanya terlihat segar seperti buah.',
    price: 135,
    rating: 4.8,
    stock: 70,
    brand: 'Romand',
    category: 'cosmetics',
    sku: 'JLT-70',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/juicy-lasting-tint1.jpeg',
    images: [
      'https://trail-running-shoe.hostmora.app/juicy-lasting-tint2.png',
      'https://trail-running-shoe.hostmora.app/juicy-lasting-tint1.jpeg',
    ],
    video:
      'https://drive.google.com/uc?id=1mT9sLrnhu2HMfjr_x8ciALnDWnkIXnBJ&export=download',
  },
  {
    title: 'Super Stay Matte Ink',
    description:
      'Maybelline Super Stay Matte Ink adalah lipstik cair matte dengan pigmen pekat yang diklaim tahan hingga 16 jam dan nyaman dipakai seharian.',
    price: 98,
    rating: 4.6,
    stock: 120,
    brand: 'Maybelline',
    category: 'cosmetics',
    sku: 'SSM-120',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/super-stay-matte-ink1.jpeg',
    images: [
      'https://trail-running-shoe.hostmora.app/super-stay-matte-ink1.jpeg',
      'https://trail-running-shoe.hostmora.app/super-stay-matte-ink2.jpeg',
    ],
    video:
      'https://drive.google.com/uc?id=1XlOz-xANnZjnZu-eGMBsn6XO7C2LIzmW&export=download',
  },
  {
    title: 'Colorfit Velvet Matte Lip Mousse',
    description:
      'Wardah Colorfit Velvet Matte Lip Mousse bertekstur mousse yang ringan dengan hasil velvet matte, tidak terasa kering dan mudah dibaurkan.',
    price: 65,
    rating: 4.7,
    stock: 90,
    brand: 'Wardah',
    category: 'cosmetics',
    sku: 'CVM-90',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/colorfit-velvet-matte-lip-mousse1.png',
    images: [
      'https://trail-running-shoe.hostmora.app/colorfit-velvet-matte-lip-mousse1.png',
      'https://trail-running-shoe.hostmora.app/colorfit-velvet-matte-lip-mousse2.webp',
    ],
    video:
      'https://drive.google.com/uc?id=1O3taQzjsdid3smVhKk8OtpKIJTNyvrHU&export=download',
  },
  {
    title: 'Copy Paste Breathable Mesh Cushion',
    description:
      'Somethinc Copy Paste Breathable Mesh Cushion memberikan coverage medium dengan hasil natural, ringan di kulit, dan dilengkapi SPF.',
    price: 169,
    rating: 4.8,
    stock: 45,
    brand: 'Somethinc',
    category: 'cosmetics',
    sku: 'CPC-45',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/copy-paste-breathable-mesh-cushion1.jpeg',
    images: [
      'https://trail-running-shoe.hostmora.app/copy-paste-breathable-mesh-cushion1.jpeg',
      'https://trail-running-shoe.hostmora.app/copy-paste-breathable-mesh-cushion2.jpeg',
    ],
    video:
      'https://drive.google.com/uc?id=1ghXDP4SbEpfcY_F-u-5Omgtzan21x3NI&export=download',
  },
  {
    title: 'Intense Matte Lip Cream',
    description:
      'Make Over Intense Matte Lip Cream adalah lip cream matte dengan warna intens dan tekstur creamy yang nyaman, cocok untuk pemakaian sehari-hari.',
    price: 110,
    rating: 4.5,
    stock: 60,
    brand: 'Make Over',
    category: 'cosmetics',
    sku: 'IML-60',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/intense-matte-lip-cream1.jpg',
    images: [
      'https://trail-running-shoe.hostmora.app/intense-matte-lip-cream2.jpeg',
      'https://trail-running-shoe.hostmora.app/intense-matte-lip-cream1.jpg',
    ],
    video:
      'https://drive.google.com/uc?id=1eArg24XC8CzSn7tbeeVBM0XRFbSsppTE&export=download',
  },
  {
    title: 'Fit Me Matte + Poreless Foundation',
    description:
      'Maybelline Fit Me Matte + Poreless Foundation adalah foundation cair dengan hasil akhir matte natural yang membantu menyamarkan tampilan pori dan mengontrol kilap.',
    price: 89,
    rating: 4.7,
    stock: 100,
    brand: 'Maybelline',
    category: 'cosmetics',
    sku: 'FMF-100',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/fit-me-matte-poreless-foundation1.jpeg',
    images: [
      'https://trail-running-shoe.hostmora.app/fit-me-matte-poreless-foundation1.jpeg',
      'https://trail-running-shoe.hostmora.app/fit-me-matte-poreless-foundation2.jpeg',
    ],
    video:
      'https://drive.google.com/uc?id=1e1jj1p3EtqXYkUTgoTNXhuiwzsdvpu2E&export=download',
  },
  {
    title: 'Lash Sensational Sky High Mascara',
    description:
      'Maybelline Lash Sensational Sky High Mascara memanjangkan dan memberi volume pada bulu mata dengan sikat fleksibel yang menjangkau setiap helai.',
    price: 129,
    rating: 4.8,
    stock: 80,
    brand: 'Maybelline',
    category: 'cosmetics',
    sku: 'LSH-80',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/lash-sensational-sky-high-mascara1.jpg',
    images: [
      'https://trail-running-shoe.hostmora.app/lash-sensational-sky-high-mascara1.jpg',
      'https://trail-running-shoe.hostmora.app/lash-sensational-sky-high-mascara2.jpeg',
    ],
    video:
      'https://drive.google.com/uc?id=1Jp_-38kBQGdCBJ0ai-Oh39lP_tlMm9Gj&export=download',
  },
  {
    title: 'Cheeky Matte Lip Cream',
    description:
      'Emina Cheeky Matte Lip Cream bertekstur creamy dengan hasil matte yang lembut, mudah diaplikasikan dan cocok untuk pemakaian sehari-hari.',
    price: 45,
    rating: 4.5,
    stock: 150,
    brand: 'Emina',
    category: 'cosmetics',
    sku: 'CML-150',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/cheeky-matte-lip-cream1.jpeg',
    images: [
      'https://trail-running-shoe.hostmora.app/cheeky-matte-lip-cream1.jpeg',
      'https://trail-running-shoe.hostmora.app/cheeky-matte-lip-cream2.jpeg',
    ],
    video:
      'https://drive.google.com/uc?id=1Z5aq9S5z8uNk2eMBC-8956i-MOhEAS3n&export=download',
  },
  {
    title: 'Mattedorable Lip Cream',
    description:
      'Hanasui Mattedorable Lip Cream adalah lip cream matte dengan pigmen pekat dan pilihan warna yang beragam, nyaman dipakai dan tidak mudah luntur.',
    price: 30,
    rating: 4.4,
    stock: 200,
    brand: 'Hanasui',
    category: 'cosmetics',
    sku: 'MLC-200',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/mattedorable-lip-cream1.jpeg',
    images: [
      'https://trail-running-shoe.hostmora.app/mattedorable-lip-cream1.jpeg',
      'https://trail-running-shoe.hostmora.app/mattedorable-lip-cream2.webp',
    ],
    video:
      'https://drive.google.com/uc?id=16p5MBzC9uo4cilmSVzVcDRMoqyHSj9vW&export=download',
  },
  {
    title: 'Eyexpert Optimum Hi-Black Eyeliner',
    description:
      'Wardah Eyexpert Optimum Hi-Black Eyeliner berwarna hitam pekat dengan ujung presisi yang memudahkan membuat garis mata tegas dan tahan lama.',
    price: 55,
    rating: 4.6,
    stock: 110,
    brand: 'Wardah',
    category: 'cosmetics',
    sku: 'EHB-110',
    thumbnail:
      'https://trail-running-shoe.hostmora.app/eyexpert-optimum-hi-black-eyeliner1.jpeg',
    images: [
      'https://trail-running-shoe.hostmora.app/eyexpert-optimum-hi-black-eyeliner1.jpeg',
      'https://trail-running-shoe.hostmora.app/eyexpert-optimum-hi-black-eyeliner2.jpeg',
    ],
    video:
      'https://drive.google.com/uc?id=1rb2qhwFm1m4v85hGnsk9v7DbaGpZEfuo&export=download',
  },
];

// Seed database
const seedItems = async (db) => {
  const Items = db.models.Items || ItemsModel(db);

  const operations = itemsData.map((item) => ({
    updateOne: {
      filter: { sku: item.sku },
      update: {
        $setOnInsert: item,
      },
      upsert: true,
    },
  }));

  const result = await Items.bulkWrite(operations);

  console.log('Items seeding completed:', {
    inserted: result.upsertedCount,
    matched: result.matchedCount,
  });

  return result;
};

export { itemsData, seedItems };
