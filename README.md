# LoveNest — Vite + React + Tailwind (RPC + Pass Write)

## Chạy dự án
```bash
npm install
npm run dev
```

## Bật cloud sync (Supabase)
1. Tạo project Supabase → Settings → API → lấy **Project URL** và **anon public key**.
2. Mở `src/App.jsx` và dán vào hai biến:
```js
const SUPABASE_URL = "https://YOUR_SUPABASE_URL.supabase.co";
const SUPABASE_ANON = "YOUR_SUPABASE_ANON_KEY";
```
3. Vào **SQL Editor** và chạy file `supabase_lovenest.sql` (đi kèm trong dự án) để tạo policy + 2 hàm RPC:
   - `update_lovenest(id, pass, data)` → ghi dữ liệu khi pass đúng
   - `set_lovenest_pass(id, old_pass, new_pass)` → đổi/đặt pass

Sau đó reload web, nhập **mã phòng** (mặc định `abeyeuebe`) và **pass** ở Cài đặt (mặc định `ebelanguoitoyeu nhất`) để LƯU lên cloud.

> Lưu ý: App **không lưu pass lên DB**, chỉ kiểm tra pass ở RPC.

## Build
```bash
npm run build
npm run preview
```
