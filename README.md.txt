# 🎳 Mini Bowling - 8086 Assembly

Bu proje, 8086 mikroişlemci mimarisi üzerinde düşük seviyeli (low-level) programlama prensipleri kullanılarak geliştirilmiş interaktif bir Text-Mode bowling oyunudur. Marmara Üniversitesi Bilgisayar Mühendisliği Mikroişlemciler dersi kapsamında geliştirilmiştir.

## 🚀 Özellikler
* **Donanım Kesmeleri (Interrupts):** Ekrana çizim, zamanlayıcı (delay) ve non-blocking klavye dinleme işlemleri için BIOS/DOS kesmeleri (INT 10h, 15h, 16h, 21h) aktif olarak kullanılmıştır.
* **Senkron Oyun Döngüsü:** Yüksek seviyeli dillerdeki render motorları yerine Frame bazlı (temizle-çiz-işle) özel bir döngü tasarlanmıştır.
* **Bellek Yönetimi:** İç içe döngülerde yazmaç (register) çakışmalarını önlemek için Yığın (Stack) mimarisi PUSH/POP komutlarıyla yönetilmiştir.
* **Çarpışma Tespiti (Collision Detection):** X ve Y koordinat düzleminde anlık konum takibi ile fizik simülasyonu yapılmıştır.

## 🕹️ Nasıl Oynanır?
1. Yön seçimi için imleç hareket ederken `Space` tuşuna basarak topun X eksenini sabitleyin.
2. Güç barı (1-9) dolup boşalırken `Space` tuşuna basarak atış kuvvetini belirleyin.
3. Toplam 5 atış hakkınız bulunmaktadır. 

## 🛠️ Kurulum ve Çalıştırma
Bu kod **emu8086** emülatörü için yazılmıştır.
1. `mini_bowling.asm` dosyasını emu8086 ile açın.
2. `Emulate` butonuna tıklayın.
3. Gelen pencerede `Run` butonuna basarak oyunu başlatabilirsiniz.
*(Akıcı bir deneyim için emülatörün alt kısmındaki `Step Delay` ayarını en aza indirmeniz tavsiye edilir).*