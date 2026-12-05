-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Gép: localhost:8889
-- Létrehozás ideje: 2026. Nov 29. 16:36
-- Kiszolgáló verziója: 8.0.44
-- PHP verzió: 8.3.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Adatbázis: `cozy_cup_integration`
--
CREATE DATABASE `cozy_cup_integration` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `cozy_cup_integration`;

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `bag`
--

CREATE TABLE `bag` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `kuponkod` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `bag_items`
--

CREATE TABLE `bag_items` (
  `id` int NOT NULL,
  `kosar_id` int NOT NULL,
  `termek_id` int NOT NULL,
  `mennyiseg` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `categories`
--

CREATE TABLE `categories` (
  `id` int NOT NULL,
  `name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `slug` varchar(50) COLLATE utf8mb4_general_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- A tábla adatainak kiíratása `categories`
--

INSERT INTO `categories` (`id`, `name`, `slug`) VALUES
(1, 'Kávé', 'kave'),
(2, 'Matcha', 'matcha'),
(3, 'Kakaó', 'kakao'),
(4, 'Kiegészítők', 'kiegeszitok');

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `login`
--

CREATE TABLE `login` (
  `id` int NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `emlekezz_ram` tinyint NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `orders`
--

CREATE TABLE `orders` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `status` varchar(30) COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'függőben',
  `total_price` decimal(10,0) NOT NULL,
  `coupon_code` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `is_deleted` tinyint DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `order_items`
--

CREATE TABLE `order_items` (
  `id` int NOT NULL,
  `order_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity` int NOT NULL,
  `unit_price` decimal(10,0) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `is_deleted` tinyint DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `products`
--

CREATE TABLE `products` (
  `id` int NOT NULL,
  `category_id` int NOT NULL,
  `name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `slug` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `description` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `price` decimal(10,0) NOT NULL,
  `image_url` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `stock` int NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `is_deleted` tinyint DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- A tábla adatainak kiíratása `products`
--



-- --------------------------------------------------------

--
-- Tábla szerkezet ehhez a táblához `registration`
--

CREATE TABLE `registration` (
  `id` int NOT NULL,
  `username` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `firstname` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `lastname` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `role` enum('user','admin') COLLATE utf8mb4_general_ci NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` datetime DEFAULT NULL,
  `is_deleted` tinyint NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- A tábla adatainak kiíratása `registration`
--



--
-- Indexek a kiírt táblákhoz
--

--
-- A tábla indexei `bag`
--
ALTER TABLE `bag`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_bag_user` (`user_id`);

--
-- A tábla indexei `bag_items`
--
ALTER TABLE `bag_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_bag_items_bag_product` (`kosar_id`,`termek_id`),
  ADD KEY `termek_id` (`termek_id`);

--
-- A tábla indexei `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_categories_slug` (`slug`);

--
-- A tábla indexei `login`
--
ALTER TABLE `login`
  ADD PRIMARY KEY (`id`);

--
-- A tábla indexei `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- A tábla indexei `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_order_items_order_product` (`order_id`,`product_id`),
  ADD KEY `product_id` (`product_id`);

--
-- A tábla indexei `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_products_slug` (`slug`),
  ADD KEY `category_id` (`category_id`);

--
-- A tábla indexei `registration`
--
ALTER TABLE `registration`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_registration_email` (`email`),
  ADD UNIQUE KEY `uq_registration_username` (`username`);

--
-- A kiírt táblák AUTO_INCREMENT értéke
--

--
-- AUTO_INCREMENT a táblához `bag`
--
ALTER TABLE `bag`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT a táblához `bag_items`
--
ALTER TABLE `bag_items`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT a táblához `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT a táblához `login`
--
ALTER TABLE `login`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT a táblához `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT a táblához `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT a táblához `products`
--
ALTER TABLE `products`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT a táblához `registration`
--
ALTER TABLE `registration`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Megkötések a kiírt táblákhoz
--

--
-- Megkötések a táblához `bag`
--
ALTER TABLE `bag`
  ADD CONSTRAINT `bag_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `registration` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Megkötések a táblához `bag_items`
--
ALTER TABLE `bag_items`
  ADD CONSTRAINT `bag_items_ibfk_1` FOREIGN KEY (`kosar_id`) REFERENCES `bag` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `bag_items_ibfk_2` FOREIGN KEY (`termek_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Megkötések a táblához `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `registration` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Megkötések a táblához `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Megkötések a táblához `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

ALTER TABLE products ADD COLUMN recommendation VARCHAR(500) NOT NULL DEFAULT '', ADD COLUMN subcategory VARCHAR(50) NULL;
ALTER TABLE orders ADD COLUMN request_id VARCHAR(36) NULL, ADD COLUMN shipping INT NOT NULL DEFAULT 0,
 ADD COLUMN payment VARCHAR(20) NULL, ADD COLUMN checkout_name VARCHAR(161) NULL,
 ADD COLUMN checkout_email VARCHAR(254) NULL, ADD COLUMN phone VARCHAR(30) NULL,
 ADD COLUMN zip VARCHAR(4) NULL, ADD COLUMN city VARCHAR(100) NULL, ADD COLUMN street VARCHAR(200) NULL,
 ADD COLUMN note VARCHAR(500) NULL, ADD UNIQUE KEY uq_checkout_request(user_id,request_id);

INSERT INTO products(id,category_id,name,slug,description,price,image_url,stock,is_deleted,recommendation,subcategory) VALUES
(101,1,'Klasszikus kávépor','cozy-101','Gazdag aromájú klasszikus kávé.',2690,'kavek/klasszikuskave.png',25,0,'Klasszikus reggeli kávéhoz vagy tejes italok alapjaként is kipróbálhatod.',NULL),
(102,1,'Vaníliás kávépor','cozy-102','Lágy vaníliás ízvilág.',2890,'kavek/vaniliaskave.png',25,0,'A vaníliás íz jól illik egy habos lattéhoz vagy jeges tejes kávéhoz.',NULL),
(103,1,'Mogyorós kávépor','cozy-103','Különleges mogyorós aroma.',2990,'kavek/mogyoroskave.png',25,0,'Próbáld ki tejhabbal vagy egy mogyorós desszert mellé.',NULL),
(104,1,'Karamellás kávépor','cozy-104','Édes, krémes karamellás íz.',2990,'kavek/karamellaskave.png',25,0,'Karamellás latte vagy jegeskávé készítéséhez is jó választás.',NULL),
(105,1,'Fahéjas kávépor','cozy-105','Melengető fahéjas kávé.',2890,'kavek/fahejaskave.png',25,0,'Tejjel és egy kevés fahéjjal hangulatos, fűszeres kávéital készülhet belőle.',NULL),
(106,1,'Ír krémes kávépor','cozy-106','Krémes, különleges kávéélmény.',3190,'kavek/irkremeskave.png',25,0,'Desszert jellegű tejes kávéhoz ajánljuk.',NULL),
(107,1,'Erős pörkölésű kávépor','cozy-107','Intenzív, karakteres íz.',2790,'kavek/erosporkolesukave.png',25,0,'Ha a határozott kávéízt kedveled, önmagában vagy tejjel is kipróbálhatod.',NULL),
(108,1,'Koffeinmentes kávépor','cozy-108','Kávéélmény koffein nélkül.',2990,'kavek/koffeinmenteskave.png',25,0,'A klasszikus kávéíz kedvelőinek, akik koffeinmentes változatot keresnek.',NULL),
(109,1,'Mokkás kávépor','cozy-109','Csokoládés, gazdag ízvilág.',3190,'kavek/mokkaskave.png',25,0,'Tejjel és kakaós ízekkel kombinálva mokkás latte alapja lehet.',NULL),
(110,1,'Mézeskalácsos kávépor','cozy-110','Fűszeres, ünnepi kávékülönlegesség.',3190,'kavek/mezeskalacskave.png',25,0,'Különösen jól illik a mézeskalácsos desszertek és tejes italok mellé.',NULL),
(111,1,'Kókuszos kávépor','cozy-111','Lágy, egzotikus kókuszos íz.',3090,'kavek/kokuszoskave.png',25,0,'Kókuszos latte vagy jeges tejes kávé alapjaként is kipróbálható.',NULL),
(112,1,'Pisztáciás kávépor','cozy-112','Krémes, pisztáciás különlegesség.',3390,'kavek/pisztaciaskave.png',25,0,'A pisztáciás íz jól párosítható tejhabbal és desszertekkel.',NULL),
(113,1,'Fehércsokoládés kávépor','cozy-113','Édes fehércsokoládés íz.',3290,'kavek/fehercsokiskave.png',25,0,'Tejes kávékhoz, különösen fehércsokoládés lattéhoz ajánljuk.',NULL),
(114,1,'Sós karamellás kávépor','cozy-114','Édes és sós ízek harmóniája.',3290,'kavek/soskaramellaskave.png',25,0,'A sós-édes ízvilág jól illik egy krémes jegeskávéhoz.',NULL),
(115,1,'Mandulás kávépor','cozy-115','Finom mandulás aroma.',3090,'kavek/mandulaskave.png',25,0,'Mandulás desszertek mellé vagy tejes kávékhoz is kipróbálható.',NULL),
(116,1,'Narancsos kávépor','cozy-116','Frissítő, gyümölcsös íz.',3090,'kavek/narancsoskave.png',25,0,'A citrusos ízek kedvelőinek, akár jeges változatban is.',NULL),
(117,1,'Málnás kávépor','cozy-117','Gyümölcsös, édes kávékülönlegesség.',3190,'kavek/malnaskave.png',25,0,'Málnás tejes kávé vagy gyümölcsös desszert mellé ajánljuk.',NULL),
(118,1,'Fűszeres chai kávépor','cozy-118','Fahéjas, fűszeres kávéélmény.',3290,'kavek/fuszereschaikave.png',25,0,'A chai jellegű fűszeres íz tejjel is jól párosítható.',NULL),
(1,2,'Epres Matcha','cozy-1','Prémium matcha eperízesítéssel.',3590,'matchak/epresmatchapor.png',25,0,'Jeges epres matcha lattéhoz is kipróbálható; a Receptek oldalon ötletet is találsz hozzá.',NULL),
(2,2,'Vaníliás Matcha','cozy-2','Lágy, vaníliás matcha.',3490,'matchak/vaniliasmatchapor.png',25,0,'Vaníliás matcha latte készítéséhez vagy önmagában is kipróbálható.',NULL),
(3,2,'Original Matcha','cozy-3','Klasszikus, karakteres matcha íz.',3290,'matchak/originalmatchapor.png',25,0,'Hagyományos matcha italhoz vagy tejes matcha lattéhoz is használható.',NULL),
(4,2,'Málnás Matcha','cozy-4','Gyümölcsös, enyhén savanykás málnaíz.',3590,'matchak/malnasmatchapor.png',25,0,'Jeges, gyümölcsös matcha italokhoz ajánljuk.',NULL),
(5,2,'Áfonyás Matcha','cozy-5','Kellemesen gyümölcsös áfonyás íz.',3690,'matchak/afonyasmatchapor.png',25,0,'Áfonyás matcha latte vagy gyümölcsös desszert mellé is illik.',NULL),
(6,2,'Citromos Matcha','cozy-6','Frissítő, citrusos matcha.',3490,'matchak/citromosmatchapor.png',25,0,'Frissítő, citrusos jeges matcha italhoz ajánljuk.',NULL),
(7,2,'Mangós Matcha','cozy-7','Trópusi, gyümölcsös mangóíz.',3690,'matchak/mangosmatchapor.png',25,0,'Mangós, trópusi hangulatú matcha lattéhoz is kipróbálható.',NULL),
(8,2,'Kókuszos Matcha','cozy-8','Lágy, krémes kókuszos íz.',3590,'matchak/kokuszosmatchapor.png',25,0,'Kókuszos tejitalokkal kombinálva különleges matcha latte készülhet belőle.',NULL),
(9,2,'Mentás Matcha','cozy-9','Friss, mentás ízvilág.',3490,'matchak/mentasmatchapor.png',25,0,'Mentás jeges matcha italhoz vagy önmagában is kipróbálható.',NULL),
(10,2,'Karamellás Matcha','cozy-10','Édes, krémes karamellás íz.',3690,'matchak/karamellasmatchapor.png',25,0,'Karamellás tejes matcha latte alapjaként ajánljuk.',NULL),
(11,2,'Csokoládés Matcha','cozy-11','Gazdag, csokoládés ízvilág.',3690,'matchak/csokoladesmatchapor.png',25,0,'Csokoládés jellegű matcha latte vagy desszert mellé is illik.',NULL),
(12,2,'Pisztáciás Matcha','cozy-12','Különleges, lágy pisztáciás íz.',3890,'matchak/pisztaciasmatchapor.png',25,0,'Pisztáciás tejes matcha italhoz és desszertek mellé ajánljuk.',NULL),
(201,3,'Klasszikus kakaópor','cozy-201','Gazdag, lágy kakaóíz.',2490,'kako/klasszikuskakaopor.png',25,0,'Meleg vagy hideg kakaóitalhoz, illetve kakaós desszertek ízesítéséhez is kipróbálható.',NULL),
(202,3,'Vaníliás kakaópor','cozy-202','Lágy, krémes vaníliás íz.',2690,'kako/vaniliaskakaopor.png',25,0,'Vaníliás tejes kakaóhoz vagy desszertitalokhoz ajánljuk.',NULL),
(203,3,'Mogyorós kakaópor','cozy-203','Krémes, mogyorós kakaó.',2790,'kako/mogyoroskakaopor.png',25,0,'Mogyorós desszertek mellé vagy habos kakaóitalhoz is jó választás.',NULL),
(204,3,'Karamellás kakaópor','cozy-204','Édes, krémes karamellás íz.',2790,'kako/karamellaskakaopor.png',25,0,'Tejjel kombinálva karamellás desszertital alapja lehet.',NULL),
(205,3,'Fahéjas kakaópor','cozy-205','Melengető, fahéjas kakaó.',2690,'kako/fahejaskakaopor.png',25,0,'Egy fűszeres, meleg kakaóhoz vagy fahéjas desszert mellé ajánljuk.',NULL),
(206,3,'Ír krémes kakaópor','cozy-206','Lágy, krémes kakaókülönlegesség.',2890,'kako/irkremeskakaopor.png',25,0,'Krémes jellegű tejes kakaóhoz, desszertitalokhoz is kipróbálható.',NULL),
(207,3,'Étcsokoládés kakaópor','cozy-207','Intenzív, gazdag csokoládéíz.',2890,'kako/etcsokoladeskakaopor.png',25,0,'Az intenzív csokoládés íz kedvelőinek, meleg vagy hideg kakaóhoz.',NULL),
(208,3,'Fehércsokoládés kakaópor','cozy-208','Édes, lágy fehércsokoládés íz.',2990,'kako/fehercsokoladeskakaopor.png',25,0,'Fehércsokoládés ízvilágú tejes italok és desszertek mellé ajánljuk.',NULL),
(209,3,'Sós karamellás kakaópor','cozy-209','Édes és enyhén sós karamell.',2990,'kako/soskaramellaskakaopor.png',25,0,'A karamellás és enyhén sós ízek kedvelőinek, habos kakaóhoz.',NULL),
(210,3,'Málnás kakaópor','cozy-210','Gyümölcsös, édes kakaóíz.',2890,'kako/malnaskakaopor.png',25,0,'Málnás desszertekhez vagy gyümölcsös jellegű kakaóitalhoz illik.',NULL),
(211,3,'Narancsos kakaópor','cozy-211','Frissítő, citrusos kakaó.',2790,'kako/narancsoskakaopor.png',25,0,'Narancsos-csokoládés ízpárosításhoz ajánljuk.',NULL),
(212,3,'Kókuszos kakaópor','cozy-212','Krémes, egzotikus kókuszos íz.',2890,'kako/kokuszoskakaopor.png',25,0,'Kókuszos tejes italokhoz és desszertek mellé is kipróbálható.',NULL),
(213,3,'Pisztáciás kakaópor','cozy-213','Lágy, diós kakaókülönlegesség.',3190,'kako/pisztaciaskakaopor.png',25,0,'Pisztáciás desszert mellé vagy krémes kakaóitalhoz ajánljuk.',NULL),
(214,3,'Mézeskalácsos kakaópor','cozy-214','Fűszeres, ünnepi kakaó.',2990,'kako/mezeskalacsoskakaopor.png',25,0,'Mézeskalács és más fűszeres sütemények mellé is illik.',NULL),
(215,3,'Mandulás kakaópor','cozy-215','Lágy, krémes mandulás íz.',2890,'kako/mandulaskakaopor.png',25,0,'Mandulás ízvilágú tejes kakaóhoz ajánljuk.',NULL),
(216,3,'Fehércsokoládés-málnás kakaópor','cozy-216','Fehércsokoládé és málna harmóniája.',3290,'kako/fehercsokoladeskakaopor (2).png',25,0,'A gyümölcsös és fehércsokoládés ízeket kedvelőknek.',NULL),
(217,3,'Brownie ízű kakaópor','cozy-217','Intenzív, süteményes csokoládéíz.',3190,'kako/browniekakaopor.png',25,0,'Brownie mellé vagy süteményes jellegű desszertitalhoz ajánljuk.',NULL),
(218,3,'Marcipános kakaópor','cozy-218','Édes, különleges marcipáníz.',3090,'kako/marcipanoskakaopor.png',25,0,'Marcipános desszertek mellé vagy különleges tejes kakaóhoz.',NULL),
(301,4,'Kerámiabögre','cozy-301','Bézs, rusztikus kerámiabögre, 350 ml.',2490,'kiegeszitok/keramiabogre.webp',25,0,'Mindennapi kávé, tea vagy kakaó tálalásához használható.',NULL),
(302,4,'Üvegbögre','cozy-302','Átlátszó, füles üvegbögre, 300 ml.',1690,'kiegeszitok/uvegbogre.webp',25,0,'Az átlátszó falon a réteges latte is jól látható.',NULL),
(303,4,'Dupla falú üvegpohár','cozy-303','Elegáns, hőszigetelő falú pohár, 250 ml.',2990,'kiegeszitok/duplafalupohar.webp',25,0,'Réteges kávék, matcha latte és más italok tálalásához ajánljuk.',NULL),
(304,4,'Termoszbögre','cozy-304','Fedeles, bézs utazóbögre, 400 ml.',5990,'kiegeszitok/termoszbogre.webp',25,0,'Praktikus választás, ha magaddal vinnéd a kedvenc italodat.',NULL),
(305,4,'Szívószálas üvegpohár','cozy-305','Bambuszfedeles pohár üveg szívószállal, 450 ml.',3490,'kiegeszitok/szivoszalaspohar.webp',25,0,'Jeges kávé és hideg matcha italok tálalásához ajánljuk.',NULL),
(306,4,'Bambusz matcha habverő','cozy-306','Hagyományos bambusz habverő a matcha elkészítéséhez.',5490,'kiegeszitok/bambuszhabvero.webp',25,0,'A por és a víz összekeverésére, a matcha habosítására szolgál.',NULL),
(307,4,'Kerámia matcha tál','cozy-307','Zöld mázas, széles kerámiatál a matcha keveréséhez.',6490,'kiegeszitok/matchatal.webp',25,0,'Széles formája helyet biztosít a matcha habverővel történő keveréséhez.',NULL),
(308,4,'Kerámia habverőtartó','cozy-308','Krémszínű tartó a bambusz habverő tárolásához.',2890,'kiegeszitok/habverotarto.webp',25,0,'A matcha habverő rendezett tárolásához ajánljuk.',NULL),
(309,4,'Bambusz adagolókanál','cozy-309','Ívelt bambuszkanál a matchapor adagolásához.',1490,'kiegeszitok/bambuszkanal.webp',25,0,'A matchapor kis adagokban történő kiméréséhez használható.',NULL),
(310,4,'Matcha szűrő','cozy-310','Finom hálós acélszűrő a por átszitálásához.',1990,'kiegeszitok/matchaszuro.webp',25,0,'Az átszitálás segíthet a matchapor csomóinak fellazításában.',NULL),
(311,4,'Elektromos tejhabosító','cozy-311','Kézi habosító krémes tejhab készítéséhez.',3990,'kiegeszitok/tejhabosito.webp',25,0,'Latte, cappuccino vagy matcha ital tejhabjához használható.',NULL),
(312,4,'Rozsdamentes tejkiöntő','cozy-312','Fém tejkiöntő, 350 ml, formázott kiöntőcsőrrel.',3490,'kiegeszitok/tejkionto.webp',25,0,'Tej és tejhab adagolásához, latte készítéséhez ajánljuk.',NULL),
(313,4,'Rozsdamentes mérőkanál','cozy-313','Tartós acélkanál kávé- és kakaóporhoz.',1290,'kiegeszitok/merokanal.webp',25,0,'A porok kényelmes kiméréséhez használható.',NULL),
(314,4,'Kézi kávédaráló','cozy-314','Klasszikus, fa házas, tekerős kávédaráló.',8990,'kiegeszitok/kavedaralo.webp',25,0,'Szemes kávé kézi őrléséhez ajánljuk.',NULL),
(315,4,'Francia kávéfőző','cozy-315','Dugattyús üveg kávéfőző, 600 ml.',5490,'kiegeszitok/franciakavefozo.webp',25,0,'A szűrődugattyús kávékészítési mód kedvelőinek.',NULL),
(316,4,'Kotyogós kávéfőző','cozy-316','Klasszikus alumínium kávéfőző, 3 csészés.',6990,'kiegeszitok/kotyogos.webp',25,0,'Klasszikus kotyogós kávé elkészítéséhez használható.',NULL),
(317,4,'Kerámia kávécsepegtető','cozy-317','Krémszínű kerámia tölcsér filteres kávéhoz.',3990,'kiegeszitok/kavecsepegteto.webp',25,0,'Papírfilterrel, filteres kávé készítéséhez ajánljuk.',NULL),
(318,4,'Papír kávéfilter','cozy-318','Kúpos, natúr papírfilter, 40 darabos csomag.',1490,'kiegeszitok/papirfilter.webp',25,0,'A megfelelő méretű, kúpos filtertartóval használható.',NULL),
(319,4,'Légmentes tárolódoboz','cozy-319','Bézs, csatos fedelű tároló kávéhoz vagy teához.',3990,'kiegeszitok/tarolodoboz.webp',25,0,'A kávé vagy tea rendezett tárolásához ajánljuk.',NULL),
(320,4,'Parafa poháralátét','cozy-320','Kerek, természetes parafa poháralátét.',690,'kiegeszitok/poharalatet.webp',25,0,'A pohár alá helyezve segíthet megóvni az asztal felületét.',NULL),
(321,4,'Kávétejszín','cozy-321','10%-os kávétejszín, 200 ml.',490,'kiegeszitok/kavetejszin.webp',25,0,'Kávé vagy más tejes ital krémesítéséhez ajánljuk.','tejszinek'),
(322,4,'Habtejszín','cozy-322','30%-os habtejszín, 200 ml, desszertekhez is.',790,'kiegeszitok/habtejszin.webp',25,0,'Habos desszertekhez és a megfelelő elkészítés mellett tejszínhabhoz is használható.','tejszinek'),
(323,4,'Zabkrém','cozy-323','Lágy, zabalapú növényi tejszínhelyettesítő, 200 ml.',690,'kiegeszitok/zabkrem.webp',25,0,'Növényi alternatíva italok és krémes ételek készítéséhez.','tejszinek'),
(324,4,'Kókuszkrém','cozy-324','Krémes, kókuszalapú növényi alternatíva, 200 ml.',890,'kiegeszitok/kokuszkrem.webp',25,0,'Kókuszos desszertekhez, italokhoz és krémes fogásokhoz is kipróbálható.','tejszinek'),
(325,4,'Laktózmentes tejszín','cozy-325','Laktózmentes, tejalapú tejszín, 200 ml.',690,'kiegeszitok/laktozmentes-tejszin.webp',25,0,'A laktózmentes tejalapú alternatívát keresőknek; nem tejmentes.','tejszinek'),
(326,4,'Főzőtejszín','cozy-326','20%-os főzőtejszín mártásokhoz és krémlevesekhez, 200 ml.',590,'kiegeszitok/fozotejszin.webp',25,0,'Mártásokhoz, levesekhez és főtt krémes ételekhez ajánljuk.','tejszinek'),
(327,4,'Mandulakrém','cozy-327','Enyhén diós ízű, mandulaalapú növényi krém, 200 ml.',790,'kiegeszitok/mandulakrem.webp',25,0,'Mandulás ízű krémes fogásokhoz vagy desszertekhez is kipróbálható.','tejszinek'),
(328,4,'Szójatejszín','cozy-328','Selymes, szójaalapú növényi tejszínhelyettesítő, 200 ml.',690,'kiegeszitok/szojatejszin.webp',25,0,'Növényi tejszínhelyettesítő krémes ételekhez és italokhoz.','tejszinek'),
(329,4,'Rizskrém','cozy-329','Semleges ízű, rizsalapú növényi krém, 200 ml.',650,'kiegeszitok/rizskrem.webp',25,0,'Semlegesebb ízű alternatíva ételek krémesítéséhez.','tejszinek'),
(330,4,'Kesudiókrém','cozy-330','Krémes, kesudióalapú növényi alternatíva, 200 ml.',990,'kiegeszitok/kesudiokrem.webp',25,0,'Kesudióalapú krém, desszertekhez és krémes fogásokhoz.','tejszinek'),
(331,4,'Vaníliás kávékrém','cozy-331','Vaníliás ízesítésű, tejalapú kávékrém, 200 ml.',790,'kiegeszitok/vanilias-kavekrem.webp',25,0,'Vaníliás ízű tejes kávéhoz és desszertitalokhoz ajánljuk.','tejszinek'),
(332,4,'Karamellás kávékrém','cozy-332','Karamellás ízesítésű, tejalapú kávékrém, 200 ml.',790,'kiegeszitok/karamellas-kavekrem.webp',25,0,'Karamellás tejes kávé és desszertitalok ízesítéséhez ajánljuk.','tejszinek');


CREATE TABLE favorites (
 user_id INT NOT NULL,
 product_id INT NOT NULL,
 PRIMARY KEY (user_id,product_id),
 FOREIGN KEY (user_id) REFERENCES registration(id) ON DELETE CASCADE,
 FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
