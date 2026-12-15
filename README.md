# Fit-Buddy-Application
FitBuddy – แอปหาเพื่อนเล่นกีฬา จับคู่ จองสนาม สะสม FIT points (Flutter)

**Stack:** Flutter · Riverpod · go_router · Supabase (Auth, Postgres, Realtime)

แผนงานดูได้ที่ [docs/ROADMAP.md](docs/ROADMAP.md)

## เริ่มต้น (ครั้งแรก)

1. ติดตั้ง [Flutter](https://docs.flutter.dev/get-started/install) และตรวจด้วย `flutter doctor`
2. สร้างโฟลเดอร์ Android/iOS (ไฟล์ที่มีอยู่แล้วจะไม่ถูกเขียนทับ)
   ```bash
   flutter create . --org com.synkronix --project-name fit_buddy --platforms android,ios
   flutter pub get
   ```
3. รันแอป (ยังไม่ต้องมี Supabase ก็รันได้ จะข้ามหน้า login ไปก่อน)
   ```bash
   flutter run
   ```

## เชื่อม Supabase (สัปดาห์ 2)

1. สร้างโปรเจคที่ [supabase.com](https://supabase.com) แล้วเปิด SQL Editor รันไฟล์ `supabase/migrations/0001_init.sql`
2. คัดลอก `env.example.json` เป็น `env.json` แล้วใส่ URL กับ anon key
   (`env.json` อยู่ใน `.gitignore` แล้ว ห้าม commit)
3. ตั้งค่าอีเมลลืมรหัสผ่าน: Authentication → Email Templates → **Reset Password**
   ใส่ `{{ .Token }}` ลงในเนื้อหาอีเมล (แอปให้ผู้ใช้กรอกรหัส 6 หลัก แทนการกดลิงก์)
4. รันแอปด้วย
   ```bash
   flutter run --dart-define-from-file=env.json
   ```

ลำดับการเข้าใช้: Sign up → (ยืนยันอีเมล ถ้าเปิดไว้) → หน้าคำถามแรกเข้า (กีฬา ระดับ ตำแหน่ง)
→ หน้าหลัก ผู้ใช้ที่ตอบคำถามแล้วจะมี `onboarded: true` ใน user metadata
