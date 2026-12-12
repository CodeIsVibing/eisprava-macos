# TODO: oružni list i dozvola za nošenje oružja

Istraživanje: 05.12.2026. Pravni osnov je novi Zakon o oružju i municiji („Sl. glasnik RS“ 63/2026). Usvojen je 10.07.2026, a primenjuje se od **18.04.2027**. Brojevi članova u ovom spisku odnose se na taj zakon (tekst usvojenog zakona sa sajta Narodne skupštine, 2044-26).

## Šta ljudi traže, šta im fali, šta ih nervira

**Vlasnici oružja**
- Procedura je složena, nejasna i skupa: lekarski pregled, takse, obrazac, više odlazaka u policiju.
- Rokove pamte sami, a kazna za propušten rok ide do 150.000 dinara, uz oduzimanje oružja.
- Novi zakon donosi nova pravila: 100 metaka za oružje za ličnu bezbednost, kasa za pet i više komada, stroža posluga, nasleđe za godinu dana. Malo ko ih zna napamet.
- Odobrenje za nabavku čeka se i do dva meseca, a važi samo šest meseci. Posle toga sve kreće iz početka.
- MUP aplikacija za čitanje oružnog lista (CEDO) je za Windows. Za Mac nema ništa (nije provereno da li postoji novija verzija).

**Prodavnice oružja i municije**
- Evidenciju vode u pisanom i elektronskom obliku, trajno (čl. 97).
- Za svaku prodaju prepisuju ručno: kategoriju, marku, model, kalibar, fabrički broj, broj isprave, izdavaoca, datum, ime, JMBG, broj lične karte, prebivalište (čl. 94).
- Svaku prodaju prijavljuju MUP-u u roku od 15 dana (čl. 63).
- Izvod iz evidencija za prethodnu godinu šalju do 31. januara, elektronski (čl. 97).
- Pre prodaje proveravaju oružni list u MUP aplikaciji (čl. 63, 64).
- Municiju prodaju samo za kalibar koji kupac ima registrovan (čl. 36). Za oružje za ličnu bezbednost prodaju samo uz odobrenje, najviše 100 komada godišnje.

**Civilna strelišta**
- Za svakog korisnika vode evidenciju: ime, prezime, JMBG, broj lične karte ili pasoša, vreme, kalibar i količinu municije, korišćeno oružje (čl. 96).
- Korisnik mora imati 18 godina i važeću ličnu kartu ili pasoš (čl. 67).
- Instruktor mora da upozna korisnika sa bezbednim rukovanjem, osim ako korisnik ima oružni list ili je sportski strelac (čl. 67).
- Svako takmičenje prijavljuju MUP-u najkasnije 72 sata ranije (čl. 71).

**Serviseri oružja**
- Vode evidenciju popravljenog i prepravljenog oružja sa podacima iz isprava o oružju (čl. 95).
- Svaku prepravku prijavljuju MUP-u u roku od 15 dana, sa oznakama zamenjenih delova (čl. 60).
- Zamenjeni označeni deo vraćaju vlasniku, a vlasnik ga predaje MUP-u u roku od osam dana (čl. 60).

**Lovačka i streljačka udruženja, klubovi**
- Posluga oružja članovima ima uslove i rokove (čl. 45), a evidenciju posluge vode firme (čl. 92).
- Sportski strelci dokazuju aktivnost na svake dve godine, do 31. januara (čl. 49).

## TODO

### 0. Preduslov: urađeno 12.12.2026
- [x] Pravi oružni list snimljen (pun snimak 25 min + ispravljen brz snimak; vlasnik dao dozvolu). Šifrovano u `~/Documents/eIsprava snimci kartica/` (`…-Oružni list-…`), virtuelna kartica: `--virtual-card=Oružni`. Anonimna kopija u repou: `Tests/dumps/oruzni-list-anon.json` (self-test je čita).
- [x] Format: isti kao lična karta (simple TLV, tag i dužina po 2 bajta, little-endian; zaglavlje fajla 4 bajta), tekst UTF-16LE, datumi ASCII DDMMYYYY. Čitanje ne traži PIN.
- [x] Pun snimak (sve 3 aplikacije, svih 65.536 ID-jeva fajlova, troslovni SER* AID-ovi) nije našao ništa van spiska ispod.
- [ ] Fotografisati odštampana polja kartice: nije urađeno, kartica vraćena.
- [ ] MUP CEDO poređenje: nije urađeno.
- [ ] Prepoznati vrstu isprave: tag 1558 nosi pun naziv („ОРУЖНИ ЛИСТ ЗА ДРЖАЊЕ И НОШЕЊЕ ОРУЖЈА“). Ostale vrste (lična bezbednost, pravna lica, kolekcionarski, dozvola za nošenje) nismo videli.

**Kartica:** ATR `3BFF9400008131804380318065B0850201F3120FFF82900079` (isti kao Gemalto saobraćajna), aplikacija SEROL `F3810000025345524F4C01`. Na čitanje preko kraja fajla kartica vraća `6700`, ne `6Cxx` (popravljeno u `Dump.readBinary` i `readWeaponFile`).

| Fajl | Sadržaj |
|---|---|
| 0D00 | verzija (1537, 1538) i spisak fajlova (1539) |
| 0D01 | dokument: 1552 država, 1553 izdaje, 1554 datum izdavanja, 1555 važi do, 1556 broj, 1557 serijski broj, 1558 vrsta isprave |
| 0D02 | vlasnik: 1568 prezime, 1569 ime, 1570 JMBG, 1571 datum rođenja, 1572 mesto, 1573 opština, 1574 država rođenja |
| 0D03 | adresa: 1600 država, 1601 mesto, 1602 opština, 1603 ulica, 1604 broj |
| 0D04 | oružje: 1633 = niz zapisa [dužina 2 B][TLV]; 1680 datum u budućnosti (oko 417 dana posle isteka sertifikata službenika), verovatno rok lekarskog uverenja; prikazano kao „Rok sa spiska oružja“ |
| 0D05 | fotografija: 1824 JPEG |
| 0D08 | CMS potpis „Potpisnik dokumenta“ (MUPCA Resursi 3), sadržaj = SHA-256 fajlova 0D00, 0D01, 0D02, 0D05, 0D10 redom (zaglavlje + telo) |
| 0D09 | isti potpisnik, sadržaj = SHA-256 fajla 0D03 |
| 0D0A | potpis službenika (MUP Sluzbenici CA 4), sadržaj = SHA-256 fajla 0D04, RSA PKCS#1 v1.5 direktno nad sadržajem, bez signedAttrs; sertifikat istekao 11.02.2026, lanac se proverava na dan izdavanja sertifikata |
| 0D10 | 141 B, nije TLV, nepoznato |
| 0D11 | zaštićen (`6982`), verovatno traži PIN; nije pokušavano |

Zapis oružja: 1634 evidencijski broj i mesto, 1635 izdao (PS), 1636 datum upisa, 1637 namena, 1638 vrsta (šifra, npr. `PUS-LOV-KAR-KUG`), 1639 marka, 1640 model (ne uvek), 1641 fabrički broj, 1642 kategorija, 1648 cevi = niz zapisa sa 1649 kalibar i 1650 broj cevi (ne uvek; dvocevka ima dva zapisa).

- [x] Provera potpisa 0D08 do 0D0A, lanac do MUP korena, grupa „Provera MUP potpisa“ (v2.47.0). Izmena jednog bajta u adresi ili spisku oružja daje „PODACI NE ODGOVARAJU POTPISU MUP-a“.
- [x] Šifre vrste (1638) prevedene u čitljiv tekst po delovima šifre, uz posebno polje „Šifra vrste“ (v2.47.0). Nepoznat deo šifre ostavlja šifru kakva jeste.
- [x] Demo kartica oružnog lista: `--demo --demo-weapon` (v2.47.0).

### 1. Prikaz kartice (kao za ličnu kartu i saobraćajnu)
- [x] Ekran oružnog lista: vlasnik, vrsta isprave, za svako oružje kategorija, marka, model, kalibar i fabrički broj, izdavalac, datumi (v2.46.0).
- [x] Više komada oružja na jednom listu prikazati kao listu (grupa po komadu, v2.46.0).
- [x] Kopiranje fabričkog broja jednim klikom (klik na polje kopira, od v2.46.0), plus „Kopiraj spisak oružja“ (v2.48.0).
- [x] Dozvola za nošenje: rok pet godina (čl. 46), datum sa podsetnikom i bojom, za oružje za ličnu bezbednost (v2.48.0).
- [x] Isprave izdate po starom zakonu važe do datuma na njima (čl. 112), nove nemaju rok: „Oružni list bez roka važenja“ kad datuma nema (v2.48.0).
- [x] „Upiši u formu“ (⌃⌥V) i Word šabloni: polja oružnog lista, oznake `oruzje_N_*` (v2.47.0).
- [x] Self-test sa izmišljenim podacima i demo kartica za snimke ekrana (v2.47.0).

### 2. Podsetnici za vlasnika
- [x] Lekarsko uverenje: važi do pet godina, novo se predaje najkasnije 15 dana pre isteka (čl. 14, 49). Datum se upisuje jednom (predlog iz taga 1680), podsetnik 75, 45 i 15 dana pre isteka (v2.48.0).
- [x] Dozvola za nošenje: podsetnik 60 i 30 dana pre isteka i na dan (v2.48.0).
- [x] Sportsko oružje: dokaz o takmičenju ili članstvu svake druge godine do 31. januara (čl. 49), rok sa podsetnikom (v2.48.0).
- [x] Prelazni rok: višak municije preko 100 komada predati ili prodati do 18.07.2027 (čl. 120), napomena za oružje za ličnu bezbednost (v2.48.0).
- [x] Odobrenje za nabavku municije važi 12 meseci (čl. 36): podsetnik pre isteka (v2.48.0).

### 3. Vodiči korak po korak (kao „Promena vlasnika“ za vozila)
- [x] Prodaja oružja drugom licu (čl. 33), vodič (v2.48.0).
- [x] Promena adrese (čl. 23): vodič i upozorenje kada se adresa na oružnom listu razlikuje od lične karte istog vlasnika (v2.48.0).
- [x] Nestanak oružja ili oružnog lista (čl. 55), vodič sa kopiranjem spiska oružja (v2.48.0).
- [x] Nasleđe (čl. 53), vodič (v2.48.0).
- [x] Čuvanje (čl. 37, 43): vodič i napomena prema broju i kategoriji oružja sa kartice (v2.48.0).
- [x] Posluga (čl. 45), vodič (v2.48.0). Dodati i vodiči za lekarsko uverenje, servis (čl. 60) i prelazne rokove 2027.

### 4. Obrasci i ugovori
- [x] Ugovor o kupoprodaji oružja (prodavac sa oružnog lista, kupac sa lične karte, oružje sa kartice), sa napomenom o overi kod javnog beležnika i broju odobrenja kupca (v2.47.0).
- [x] „Korisnik strelišta“: evidencija iz čl. 96 i izjava o bezbednom rukovanju, provera 18 godina i važenja lične karte, oružni list u čitaču označava da upoznavanje nije obavezno (v2.49.0).
- [x] „Prijemnica oružja za servis“ i „Potvrda o vraćenom delu oružja“ sa rokom od 8 dana (čl. 60) (v2.49.0).
- [x] Komisiona prodaja oružja: ugovor (v2.49.0); evidencija u tački 5.
- [x] „Izjava o nestanku oružja“ za vlasnika, sa svim oružjem sa kartice (čl. 55) (v2.49.0).

### 5. Evidencija za prodavnice oružja (najveća korist)
- [x] Knjiga nabavljenog i prodatog oružja i municije sa svim poljima iz čl. 94. Kupac se upisuje sa lične karte, oružje i isprava sa oružnog lista. (v2.50.0: „Evidencija oružja“, upisi Nabavka, Prodaja oružja, Prodaja municije)
- [x] Provera kalibra: upozorenje ako municija nije za kalibar upisan na oružnom listu (čl. 36). (v2.50.0)
- [x] Oružje za ličnu bezbednost: broj odobrenja za municiju, najviše 100 komada (čl. 36, 64). (v2.50.0: upozorenje i provera do 100 komada)
- [x] Polje „Provereno u MUP aplikaciji“ pre svake prodaje (čl. 63, 64). Direktnu vezu sa MUP aplikacijom nije moguće napraviti, jer nema javnog pristupa. (v2.50.0)
- [x] Spisak prodaja koje još nisu prijavljene MUP-u, sa brojem preostalih dana od 15 (čl. 63). (v2.50.0, i za prepravke; podsetnik 3 dana pre roka)
- [x] Godišnji izvod za MUP do 31. januara, izvoz u Excel i PDF, sa podsetnikom u januaru (čl. 97). (v2.50.0: Excel; PDF kao knjiga za štampu; podsetnik 10. januara)
- [x] Evidencija komisione prodaje i opreme za punjenje municije (čl. 94). (v2.50.0: komisiona prodaja; oprema za punjenje ostaje kroz upis Nabavka/Prodaja sa napomenom)
- [x] Trajno čuvanje: rezervna kopija i izvoz cele evidencije (čl. 97). (v2.50.0: rezervna kopija obuhvata evidenciju i ključ)

### 6. Evidencija za civilna strelišta
- [x] Knjiga korisnika iz čl. 96: lična karta ili pasoš daje ime, JMBG i broj isprave, oružni list daje oružje. (v2.50.0: upis Korišćenje strelišta; video zapis od 30 dana nije deo aplikacije)
- [x] Provera 18 godina i važenja lične karte pri upisu (čl. 67) (v2.49.0, u obrascu).
- [x] Oznaka „ima oružni list, bez obaveznog upoznavanja“ kad je oružni list očitan (čl. 67) (v2.49.0).
- [x] Kalibar i broj potrošenih metaka po dolasku, zbir po danu. (v2.50.0, po upisu; zbir po danu kroz Excel)
- [x] „Obaveštenje o takmičenju“ sa izračunatim rokom od 72 sata (čl. 71) (v2.49.0).
- [x] Izvoz za godišnji izvod (čl. 97). (v2.50.0)

### 7. Evidencija za servisere oružja
- [x] Knjiga popravljenog i prepravljenog oružja sa podacima sa oružnog lista (čl. 95). (v2.50.0: upisi Popravka i Prepravka)
- [x] Rok od 15 dana za prijavu prepravke MUP-u, sa spiskom neprijavljenih (čl. 60). (v2.50.0)
- [x] Potvrda vlasniku o vraćenom zamenjenom delu sa datumom do kog ga predaje (čl. 60) (v2.49.0).

### 8. Klubovi i udruženja
- [x] Evidencija posluge oružja (čl. 92), sa trajanjem do šest meseci godišnje kad vlasnik nije prisutan (čl. 45). (v2.50.0: upisi Posluga i Prijem na čuvanje, oznaka kada je oružje vraćeno)
- [x] Spisak članova i njihovog oružja, sa podsetnikom za dvogodišnji dokaz sportskih strelaca (čl. 49) (v2.50.0: upis „Član kluba“ u evidenciji oružja).

### 9. Zaštita podataka
- [x] Za ove evidencije zakon traži JMBG (čl. 92 do 96). JMBG se upisuje samo u njih, nigde drugde, kao i do sada. (v2.50.0: JMBG samo u evidenciji oružja)
- [x] Evidencije šifrovane na disku i zaključane lozinkom ili Touch ID-jem. (v2.50.0: AES-GCM, Touch ID ili lozinka; ključ uz podatke, zbog rezervne kopije)
- [x] Napomena u aplikaciji: evidencija se čuva samo na ovom Mac-u, a za rezervnu kopiju je odgovoran korisnik. (v2.50.0)

### Kasnije, kad MUP objavi
- [ ] Jedinstvena evidencija MUP-a (čl. 97 stav 8): kad bude postojala, firme unose podatke tamo i više ne vode papirnu knjigu. Pratiti da li će imati uvoz iz fajla.
- [ ] Novi pravilnici o obrascima i evidencijama (čl. 122): uskladiti polja kad budu objavljeni.

## Ko ima najviše koristi
1. Prodavnice oružja i municije (tačke 5, 4).
2. Civilna strelišta i streljački klubovi (tačke 6, 8).
3. Serviseri oružja (tačka 7).
4. Vlasnici oružja i lovci (tačke 1, 2, 3).
5. Advokati i javni beležnici kod prodaje oružja (tačka 4).

## Izvori
- Zakon o oružju i municiji, usvojeni tekst: https://www.parlament.gov.rs/upload/archive/files/lat/pdf/zakoni/14_saziv/2044-26-lat..pdf
- Paragraf, usvajanje zakona: https://www.paragraf.rs/dnevne-vesti/140726/140726-vest3.html
- Glas javnosti, početak primene: http://www.glas-javnosti.rs/vesti/drustvo/novi-zakon-o-oruzju-stupio-na-snagu-kada-pocinje-primena-i-koja-su-ogranicenja-uvedena
- Overa, pregled izmena: https://www.overa.rs/novi-zakon-o-oruzju-i-municiji/
- Nova ekonomija, frustracije pri zameni: https://novaekonomija.rs/vesti-iz-zemlje/zamena-oruznih-listova-slozen-nejasan-i-skup-proces
- Lorist forum, čekanje odobrenja: https://www.lorist.co.rs/forum/index.php?topic=7758.0
- MUP, oružje i aplikacija CEDO: https://www.mup.rs/wps/portal/sr/gradjani/dokumenta/

## Zaokruženo 12.12.2026 (v2.51.0)

Bez kartice je urađeno sve što može: podsetnik za istek oružnog lista, izvoz svakog oružja u Excel i oružni list u tekstovima aplikacije i README-u. Otvorene stavke iznad traže novu karticu (fotografija polja, CEDO, ostale vrste isprava) ili novi propis (jedinstvena evidencija MUP-a, pravilnici). Kada stignu, kreće se odatle.
