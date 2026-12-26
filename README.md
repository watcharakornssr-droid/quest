# Quest Survival: Escape from AI

เกม 3D แอ็กชันผจญภัยสอนพื้นฐานการเขียนโปรแกรม สร้างด้วย **Godot 4.7** ผู้เล่นรับบทเป็นครู 1 ใน 4 คน ทำเควสในตึก เก็บชิ้นส่วนมาประดิษฐ์อาวุธ และหนีออกจากเมืองที่ AI ยึดครอง

![หน้าเลือกตัวละคร](docs/select.png)
![ในเกม](docs/gameplay.png)

## เปิดเกม

1. ติดตั้ง [Godot 4.7](https://godotengine.org/download) ขึ้นไป (รุ่น Standard)
2. ดาวน์โหลดหรือ clone โปรเจกต์นี้
3. เปิด Godot → **Import** → เลือกไฟล์ `project.godot`
4. รอ import ไฟล์ครั้งแรกให้เสร็จ แล้วกด **F5**

ไม่ต้องติดตั้งปลั๊กอินเพิ่ม และเล่นแบบออฟไลน์ได้ทันที

> เกมใช้ฟอนต์ภาษาไทยของเครื่อง ถ้าตัวอักษรไทยไม่ขึ้น ให้ติดตั้ง Noto Sans Thai หรือ Sarabun

## ด่าน

| ด่าน | เนื้อหา |
|---|---|
| Sequence City | การเขียนโปรแกรมแบบตามลำดับ |
| Decision City | การเขียนโปรแกรมแบบเลือกทำ (if / else) |
| Loop City | การเขียนโปรแกรมแบบทำซ้ำ (loop) |
| AI King Core | ด่านสุดท้าย: เผชิญหน้า AI King |

## ปุ่มควบคุม

| ปุ่ม | การทำงาน | ปุ่ม | การทำงาน |
|---|---|---|---|
| W A S D | เดิน | R | สกิลประจำตัว |
| Shift | วิ่ง | Q | EMP / ยา |
| Space | กระโดด | G | ระเบิด |
| E | โต้ตอบ / เก็บของ | F | ไฟฉาย |
| คลิกซ้าย | โจมตี | 1–6 | เลือกอาวุธ |
| ล้อเมาส์ | ซูมกล้อง | 7 | ถือกุญแจ |
| Tab | กระเป๋า | M | แผนที่ |
| Esc | พักเกม | | |

บนจอสัมผัสจะมีปุ่มบนหน้าจอให้อัตโนมัติ

## บัญชีออนไลน์ (ไม่บังคับ)

ค่าเริ่มต้นใช้บัญชีในเครื่อง ถ้าต้องการสมัครสมาชิกและเก็บเซฟบนคลาวด์ ให้ตั้งค่า Supabase ตาม [tools/supabase/README.md](tools/supabase/README.md)

**ห้ามใส่ `service_role` หรือ `secret` key ใน `system/data/supabase.json`** ใช้ได้เฉพาะ anon / publishable key

## โครงสร้างไฟล์

```
project.godot        ไฟล์หลักของโปรเจกต์
assets/              โมเดล 3D เสียง และรูปภาพ
system/scenes/       ฉากหลัก
system/scripts/      โค้ดเกม (GDScript)
system/data/         เควสและค่าเชื่อมต่อ Supabase
tools/               สคริปต์ Python สร้างโมเดลและเสียง + คู่มือ Supabase
voice_samples/       ตัวอย่างเสียง AI King
docs/                ภาพประกอบ README
```

## สร้างโมเดลใหม่ (ไม่บังคับ)

ต้องมี Python 3 รันจากโฟลเดอร์หลักของโปรเจกต์:

```
pip install -r tools/requirements.txt
python tools/modelgen/teachers.py assets/models
python tools/modelgen/people.py assets/models civ_1 civ_2
```

`teachers.py` สร้างตัวละครที่เล่นได้ ส่วน `people.py` สร้าง NPC ใส่ชื่อต่อท้ายเพื่อสร้างเฉพาะบางตัว
