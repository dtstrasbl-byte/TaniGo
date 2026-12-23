extends Reference
class_name GameData

const HOTBAR_SIZE = 10
const BAG_SIZE = 20
const GRID_W = 24
const GRID_H = 16
const TILE_PX = 64

const MAX_DAYS = 30
const MAX_ENERGY = 100
const MAX_HEARTS = 3

const TARGET_MONEY = 5000
const TARGET_HARVEST = 15
const TARGET_VARIETY = 3
const TARGET_LAND_PCT = 70.0
const TARGET_ECO = 80

const HOE_UPGRADE_COST = 800
const WATER_UPGRADE_COST = 900

const ITEMS = {
	"tool_hoe": {"name": "Cangkul", "cat": "tool", "tool": "hoe", "stack": false, "sprite": "tool_hoe", "desc": "Gemburkan tanah kosong agar siap ditanami."},
	"tool_water": {"name": "Gembor", "cat": "tool", "tool": "water", "stack": false, "sprite": "tool_water", "desc": "Siram tanaman tiap hari. Isi ulang di Kolam Air."},
	"tool_sickle": {"name": "Sabit", "cat": "tool", "tool": "sickle", "buy": 250, "stack": false, "sprite": "tool_sickle", "desc": "Potong rumput liar agar tanah tetap subur (SDG 15)."},
	"tool_axe": {"name": "Kapak", "cat": "tool", "tool": "axe", "buy": 350, "stack": false, "sprite": "tool_axe", "desc": "Bersihkan batang kayu di lahan pertanian."},
	"tool_pickaxe": {"name": "Beliung", "cat": "tool", "tool": "pickaxe", "buy": 400, "stack": false, "sprite": "tool_pickaxe", "desc": "Pecahkan batu yang menghalangi lahan."},

	"seed_padi": {"name": "Benih Padi", "cat": "seed", "crop": "padi", "buy": 100, "sell": 50, "stack": true, "sprite": "seed_padi", "desc": "Tumbuh 3 hari. Pangan pokok utama (SDG 2). Jual: Rp 280."},
	"seed_wortel": {"name": "Benih Wortel", "cat": "seed", "crop": "wortel", "buy": 120, "sell": 60, "stack": true, "sprite": "seed_wortel", "desc": "Tumbuh cepat 2 hari. Kaya vitamin A. Jual: Rp 300."},
	"seed_jagung": {"name": "Benih Jagung", "cat": "seed", "crop": "jagung", "buy": 150, "sell": 75, "stack": true, "sprite": "seed_jagung", "desc": "Tumbuh 3 hari. Sumber karbohidrat alternatif. Jual: Rp 420."},
	"seed_tomat": {"name": "Benih Tomat", "cat": "seed", "crop": "tomat", "buy": 200, "sell": 100, "stack": true, "sprite": "seed_tomat", "desc": "Tumbuh 4 hari. Hortikultura bernilai tinggi. Jual: Rp 580."},
	"seed_cabai": {"name": "Benih Cabai", "cat": "seed", "crop": "cabai", "buy": 250, "sell": 125, "stack": true, "sprite": "seed_cabai", "desc": "Tumbuh 4 hari. Nilai ekonomi tertinggi (SDG 8). Jual: Rp 750."},

	"crop_padi": {"name": "Padi Panen", "cat": "harvest", "crop": "padi", "sell": 280, "stack": true, "sprite": "crop_padi_3", "desc": "Hasil panen padi berkualitas. Jual di Pasar Kota!"},
	"crop_wortel": {"name": "Wortel Segar", "cat": "harvest", "crop": "wortel", "sell": 300, "stack": true, "sprite": "crop_wortel_3", "desc": "Wortel segar siap dijual di Pasar Kota."},
	"crop_jagung": {"name": "Jagung Manis", "cat": "harvest", "crop": "jagung", "sell": 420, "stack": true, "sprite": "crop_jagung_3", "desc": "Jagung manis hasil panen petani mandiri."},
	"crop_tomat": {"name": "Tomat Merah", "cat": "harvest", "crop": "tomat", "sell": 580, "stack": true, "sprite": "crop_tomat_3", "desc": "Tomat segar bernilai jual tinggi."},
	"crop_cabai": {"name": "Cabai Merah", "cat": "harvest", "crop": "cabai", "sell": 750, "stack": true, "sprite": "crop_cabai_3", "desc": "Cabai unggulan dengan harga pasar tertinggi."},

	"item_food": {"name": "Bekal Nasi & Sayur", "cat": "consumable", "buy": 150, "sell": 75, "energy": 40, "stack": true, "sprite": "item_food", "desc": "Pulihkan +40 Energi agar petani tetap bugar."},
	"item_compost": {"name": "Pupuk Kompos Organik", "cat": "consumable", "buy": 180, "sell": 90, "stack": true, "sprite": "item_compost", "desc": "Percepat tumbuh +1 tahap & +5 Eco-Score (SDG 12 & 15)."}
}

const CROPS = {
	"padi": {"name": "Padi", "harvest": "crop_padi", "days": 3, "fact": "SDG 2: Padi adalah tulang punggung ketahanan pangan nasional."},
	"wortel": {"name": "Wortel", "harvest": "crop_wortel", "days": 2, "fact": "SDG 2: Diversifikasi sayuran membantu memenuhi gizi seimbang."},
	"jagung": {"name": "Jagung", "harvest": "crop_jagung", "days": 3, "fact": "SDG 15: Rotasi tanaman jagung & padi menjaga keseimbangan unsur hara tanah."},
	"tomat": {"name": "Tomat", "harvest": "crop_tomat", "days": 4, "fact": "SDG 12: Perawatan rutin mencegah gagal panen dan mengurangi limbah pangan."},
	"cabai": {"name": "Cabai", "harvest": "crop_cabai", "days": 4, "fact": "SDG 8: Komoditas bernilai tinggi meningkatkan pendapatan petani lokal."}
}

const BUYABLE_TOOL_IDS = [
	"tool_sickle", "tool_axe", "tool_pickaxe"
]

const BUYABLE_IDS = [
	"seed_padi", "seed_wortel", "seed_jagung", "seed_tomat", "seed_cabai",
	"item_food", "item_compost"
]
