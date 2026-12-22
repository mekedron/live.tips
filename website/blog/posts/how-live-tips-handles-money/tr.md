---
title: live.tips parayı nasıl yönetir (yönetmez)
description: live.tips bakiyesi yok, ödeme takvimi yok, kesinti yok. İşte bu üç iddiayı cesur değil sıkıcı kılan mimari.
slug: live-tips-parayi-nasil-yonetir
---

Herhangi bir bahşiş kavanozu, açılış sayfasına "%0 komisyon" yazabilir. Asıl
ilginç soru şu: yazılımın bir pay almaya *başlaması* için ne yapması gerekirdi ve
bunun ne kadarını görebilirdin.

live.tips için cevap şu: baştan yeniden yazılması gerekirdi. Bu, niyetlerimize dair
bir söz değil; paranın nereye gittiğinin bir tarifi.

## Para hiçbir zaman bizden geçmez

Bir hayran kartla bir tutara dokunduğunda, ödeme **senin** Stripe hesabında
oluşturulur, **senin** Stripe bakiyene yerleşir ve **senin** Stripe takvimine göre
ödenir. Tek ücret, Stripe'ın kendi standart işlem komisyonudur; onu da Stripe senden
doğrudan tahsil eder, tıpkı Stripe'ı kendin entegre etmiş olsaydın olacağı gibi.

Bizim tarafımızda hiçbir bakiye yok, çünkü bize hiç para ulaşmaz. Önce parayı
tutan şeyi inşa etmeden bir yüzdeyi sıyırıp alamazdık — ve öyle bir şey de yok.

Bu, oturum açsan da açmasan da geçerli. Oturum açmanın değiştirdiği şey *veri*
yolu, para yolu değil; sonraki iki bölüm bunun tam olarak nasıl olduğu konusunda
dürüst.

## Anahtarların ve nerede durdukları

Kurulum, canlı bir gizli anahtar değil, *kısıtlı* bir Stripe API anahtarı ister —
öylelerini düpedüz reddederiz. "Kısıtlı", anahtarın iki şey yapabildiği anlamına
gelir: "ne kadar istersen öde" bahşiş bağlantısını oluşturmak ve hesabındaki ödemeleri
okumak. Bakiyeni okuyamaz, para çekimlerini tetikleyemez, iade yapamaz ya da para
taşıyamaz. Ödeme kayıtlarını ise *okuyabilir* ve bunlar, ad veya e-posta adresi gibi,
Stripe'ın ödeyen hakkında bildiklerini içerir. Yarın sızsa, biri sen anahtarı iptal edene
kadar hesabında bahşiş bağlantıları oluşturabilir ve o kayıtları okuyabilir. Bu, korumaya
değer.

**Hesap yokken, o anahtar bize asla ulaşmaz.** Cihazının kendi anahtar zincirinde durur
ve yalnızca TLS üzerinden `api.stripe.com` adresine gönderilir. Tarayıcı sürümünde
anahtar zinciri yoktur: anahtar o tarayıcının kendi deposunda durur; bu daha zayıf bir
korumadır, o yüzden onu yalnızca güvendiğin bir cihazda kullan. Yalnızca Stripe
kullandığın sürece hiçbir live.tips sunucusu anahtarını ya da bahşişlerini görmez.
Uygulama herkese açık döviz kurlarını çeker ve Google'ın Firebase yazılımını yükler;
ikisine de ne anahtar ne de bahşiş verilir.

**Oturum açtığında, anahtar bize taşınır** — çünkü yalnızca tek bir telefonda var
olan bir anahtar, sahnedeki tablete de hizmet edemez. Onu şifreleriz (her sır için
ayrı bir AES-256 anahtarı, o da Google Cloud KMS tarafından sarmalanır) ve hiçbir
hesabın, seninkinin bile geri okuyamayacağı, veritabanına bakanın yalnızca şifreli
metin göreceği bir yerde saklarız. Fonksiyonlarımız onun şifresini çözebilir, çünkü
onu senin adına Stripe ile konuşmak için kullanırlar. Onu yalnızca bunun için
kullanırlar ve anahtar bir daha asla bir cihaza verilmez. Açıkça söyleyelim: oturum
açmak, Stripe ile bahşiş geçmişin arasındaki yola bir live.tips sunucusu koyar. Asla
paraya değil — veriye.

## Sunucular ve yapamadıkları

İki tane var ve ikisi de asgari.

**Aktarıcı**, Revolut, MobilePay ve Monzo'nun Stripe gibi bir tarayıcıdan sürülememesi
yüzünden vardır. Hesabın olmasa bile kullanılır. Bunları etkinleştirmek, bahşiş sayfanı `tip.live.tips` adresinde
sunan bir avuç Firebase fonksiyonunu devreye sokar. Senin herkese açık bahşiş
sayfası profilini saklar — yayımlamayı seçtiğin görünen adı ve ödeme tanıtıcılarını
— ve arkasında hesap olmayan bir sayfa için hiçbir bahşiş geçmişi tutmaz: bir bahşiş
yalnızca sahnedeki cihazın onu gösterene kadar bekler ve kimsenin dönüp almadığı her
şey yaklaşık 70 dakika içinde süpürülür. Hiç para görmez ve 90 günlük hareketsizliğin ardından kendini
siler. Yalnızca Stripe kullanıyor ve hiç oturum açmıyorsan, aktarıcı hiçbir zaman bir bahşiş görmez.

**Stripe tarafı** yalnızca oturum açtığında var olur. Anahtarın artık bizde durduğu
için, uygulaman bahşiş bağlantını oluşturmayı ve bahşişlerini okumayı, sabit bir
işlem listesi içinden, bizim küçük bir fonksiyon grubumuzdan ister. Anahtarın
webhook'lara izin veriyorsa, Stripe her bahşişi ayrıca doğrudan bize bildirir;
böylece setler arasında gelenler de ulaşır. Bu, bir olayın kopyasıdır, paranın
kopyası değil. Tek bir kuruşu bile kıpırdatamaz ve yalnızca ait olduğu o tek hesaba
hizmet eder.

İki sunucu da bir pay alamaz, çünkü ikisi de paranın yanına bile yaklaşmaz. İkisinin
de yapabileceği en fazla şey arızalanmaktır — ve yalnızca Stripe kullanan, hesapsız
bir kurulum ikisine de bağlı değildir.

## Açmak zorunda olmadığın hesap

Uygulama hâlâ cihazın kendi yerel profiliyle açılıyor; her zaman olduğu gibi:
bahşiş kavanozun, anahtarın ve bahşiş geçmişin cihazında yaşıyor. (Revolut, MobilePay
veya Monzo'yu açarsan, yukarıdaki aktarıcı bahşiş sayfanı da tutar.) Kaydolunacak bir şey
yok.

Oturum açmak — Apple ile, Google ile ya da misafir olarak — artık mümkün ve tek bir
sebep için var: ikinci bir cihaz. Sahnedeki tablet ile cebindeki telefon aynı geceyi
gösterecekse, aralarında bir şeyin durması gerekir; o şey de Google'ın veritabanı
Firestore. Grupların, ayarların ve bahşiş geçmişin — hayran adları ve mesajları dahil —
orada durur; yukarıda anlatıldığı gibi şifrelenmiş Stripe anahtarın da. Sana ait köşeyi
başka hiçbir kullanıcı okuyamaz. İşletmeci olarak biz teknik olarak okuyabiliriz ve bu
erişimi yalnızca hizmeti çalıştırmak, güvenliğini sağlamak ve onarmak için kullanırız.
Adlar ve mesajlar 24 ay sonra kaldırılır. Oturum açma işleminin kendisi, yani Firebase
Authentication, Amerika Birleşik Devletleri'nde işlenir.

Bu, gizlilik hikâyesinde gerçek bir değişiklik ve sonradan keşfedilmektense açıkça
söylenmeyi hak ediyor: hesap yokken ve yalnızca Stripe ile, hiçbir live.tips sunucusu bir
bahşişi görmez; hesapla birlikte bizim sunucumuz onları saklar. Tam liste [Gizlilik
Politikası](/tr/privacy/)'nda. Bu, ikinci cihazın bedeli ve ödemek ya da reddetmek sana
kalmış. Asla dokunmadığı şey ise para: bir hesap verilerini taşır, bakiyeni değil ve hâlâ
hiçbir pay almıyoruz.

## Neden bize öylece inanmamalısın

Yukarıdakilerin hepsi doğrulanabilir. Kod tabanı MIT lisanslı ve herkese açık; site
ise GitHub Actions tarafından GitHub Pages'e dağıtılan statik bir derleme — gizli
altyapı yok, kapalı kapı ardında derlenmiş hiçbir şey yok. Bir demo bahşiş sırasında
ağ sekmesini aç ve istekleri oku.

Asıl ürün iddiası budur. Bize güvenmen gerektiği değil, kontrol edebileceğin.
