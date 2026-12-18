# Roadmap: arhiva

Završene stavke premeštene iz ROADMAP.md (18.12.2026). Otvorene stavke su u ROADMAP.md.

## Ime: eIsprava (odluka 06.12.2026, urađeno u v2.32.0)

Do v2.31 aplikacija se zvala „Čitač lične karte“. Promenjeno je sve što korisnik vidi: ime i folder aplikacije (`/Applications/eIsprava.app`), izvršni fajl (`eIsprava`), zip u release-u (`eIsprava-X.Y.Z.zip`), pomoćni proces za otvaranje pri ubacivanju kartice (`eisprava-card-watcher`, LaunchAgent `rs.eisprava.card-watcher`), folderi podataka (`~/Library/Application Support/eIsprava` i `eIsprava drajver`), poruke, README, Worker (`APP`, stranica „Moja licenca“, `FROM`).

Namerno ostaje staro:
- **Bundle ID `rs.codeisvibing.citac-licne-karte`** i ID drajvera `….token`: od njih zavise dozvola za Pristupačnost (⌃⌥V), obaveštenja, keychain (Safari) i podešavanja. Nova vrednost bi korisniku obrisala sve to.
- **Otisak računara za licencu** (`"citac-licne-karte:" + UUID`): promena bi svakom korisniku dala novu probu i odvezala ključeve.
- **GitHub repo preimenovan 06.12.2026 u `CodeIsVibing/eisprava-macos`** (od v2.32.2 u kodu). Starije verzije i dalje traže `citac-licne-karte-macos`; provereno 06.12.2026 da GitHub preusmerava API (`releases/latest`), raw `install.sh` i preuzimanje zip-a. **Nikad ne praviti novi repo sa starim imenom**: to bi prekinulo preusmerenje i ažuriranje svih starijih instalacija. Lokalni folder projekta zadržava staro ime.
- **Adresa Worker-a `citac-licne-karte-kontakt…workers.dev`**: ugrađena u instalirane verzije. Prelazak na sopstveni domen (npr. eisprava.rs) zajedno sa stranicom za kupovinu.
- **Swift target `CitacLicneKarte`** i `CitacToken.appex`: unutrašnji nazivi, korisnik ih ne vidi.

Prelaz sa stare verzije: `install.sh` briše `/Applications/Čitač lične karte.app` i stari LaunchAgent. Kada ažuriranje pokrene stara verzija iz aplikacije, na staroj putanji ostaje link ka novoj, jer stara verzija posle ažuriranja otvara baš tu putanju; nova aplikacija briše link pri prvom pokretanju (`LegacyApp`). Folder podataka se premešta pri prvom pokretanju; ako premeštanje ne uspe, koristi se stari folder. Ikonica stare aplikacije u Dock-u ostaje kao „?“ i treba je zameniti ručno.

Distribucija ostaje preko GitHub-a i Terminala, sa ad-hoc potpisom. Apple Developer članstvo se ne koristi.

## Gotovo u v2.0.0

- Mac aplikacija (SwiftUI, universal) sa automatskim čitanjem kartice i prikazom koraka.
- Lična karta (Apollo, Gemalto, nove kartice, stranci, dozvola za boravak) i zdravstvena knjižica.
- Štampa i PDF, ćirilica ili latinica.
- Lista očitanih i izvoz u CSV za Excel.
- Provera i podešavanje Firefox-a za eUpravu jednim klikom.
- Promena PIN-a.
- Provera nove verzije i ažuriranje jednim klikom.

### Podsetnici pre isteka: urađeno u v2.43.0

`CardReminders` (Checks.swift, UserDefaults `cardReminders`): lična karta 60 i 14 dana, zdravstvena 30 i 7 dana pre isteka kartice; id obaveštenja `id-expiry-…` / `card-expiry-…` + broj dana (šema lične karte iz v2.41.0 zadržana, `adopt` ih uvodi u spisak). Registracije vozila ostaju u `RegistrationReminders`, uz nazive (`registrationUntilLabels`) od v2.43.0. `SavedReminders` na dnu ekrana „Provere“ prikazuje sve i uklanja ih.

## Sledeće funkcije

### TODO: snimiti saobraćajnu kao virtuelnu karticu

- [x] **Oružni list:** snimljen 12.12.2026 (vlasnik dao dozvolu); aplikacija ga čita od v2.46.0. Detalji u TODO-ORUZNI-LIST.md.
### Virtuelne kartice za testiranje: urađeno u v2.42.0 (odluka korisnika 08.12.2026)

Prave kartice korisnika se snimaju lokalno, da se aplikacija testira i kada kartica nije u čitaču. **Snimci se nikad ne šalju online, ne idu u git i Claude ne čita njihove vrednosti** (ni snimkom ekrana): proverava se samo vrsta, broj polja i da li se poklapaju.

- Snimanje: `/Applications/eIsprava.app/Contents/MacOS/eIsprava --dump` (kartica u čitaču, aplikacija zatvorena). Samo komande za čitanje (A4/B0/B2/C0/CA), PIN se ne šalje. Brz snimak traje oko 6 min. Fajl ide u `~/Documents/eIsprava snimci kartica/` (AES-GCM, chmod 600), ključ u `~/Documents/kredencijali/eIsprava-snimci-kartica-kljuc`. U imenu fajla su vreme i vrsta dokumenta.
- Korišćenje: `--virtual-card` (najnoviji snimak), `--virtual-card=Lična|Zdravstvena|Saobraćajna|<putanja>`. `CardMonitor` tada ne prati čitač; `withCard` čita snimak, pa rade i sertifikati. Potpis ne radi (privatni ključ ne izlazi sa čipa), PIN brojač nije dostupan. Radi i u debug build-u (ne treba entitlement).
- Provera snimka: `--virtual-compare --virtual-card=Lična` sa pravom karticom u čitaču (potpisana app). Izlaz: vrsta, broj polja, fotografija, nazivi polja koja se razlikuju.
- Snimljeno: lična karta korisnika 08.12.2026 (4 aplikacije, 19 fajlova, poklapa se sa karticom: 13/13 polja, ista fotografija). Postoji i stariji snimak lične karte od 06.12.2026. Zdravstvena knjižica korisnika 08.12.2026 (6 aplikacija, 11 fajlova, snimanje 11 min, 23/23 polja, ista fotografija). Oružni list 12.12.2026 (pozajmljena kartica, vraćena; anonimna kopija služi za internu proveru). Sledeće: saobraćajna (kada je korisnik donese). Snimci se brišu kada korisnik kaže.

### Provere u javnim registrima: urađeno u v2.41.0 (besplatno, odluka korisnika 08.12.2026: „napravi sve“)

Ekran „Provere“ (`Checks.swift`, ruta `.checks`). Isti obrazac kao provera kazni: zvanična stranica radi skrivena, aplikacija je popuni i pokaže svoj odgovor. Sliku sa tekstom (captcha) prepisuje korisnik; aplikacija je nikad ne rešava (i ne koristi audio dugme biračkog spiska koje izgovara rešenje). Svaka provera je `WebCheck`: URL, skripta za popunjavanje, regex zahteva čiji je odgovor rezultat (`hook`), ili, za sajtove koji odgovaraju novom stranicom, novi redovi teksta posle slanja (`page`).

- Birački spisak: upit.birackispisak.gov.rs, polja `JMBG`, `Document` (9 cifara, „Broj dokumenta“), `Attempt`, slika `#-xcaptcha-image`. Odgovor je nova stranica; stvarni izgled odgovora još nije viđen, pa aplikacija prikazuje nove redove teksta. Doraditi posle prve prave provere.
- RFZO overa: na rfzo.rs aplikacija otvori dijalog sajta (`proveraOvere()`), upiše broj kartice i LBO i pritisne dugme; sajt sam šalje `api_overa.php`. Odgovor: `[{overena_do_poslednja, ustanova_naziv}]`, prazan niz kada nema podataka (provereno nulama).
- RFZO izabrani lekar: `proveraRil()`, JMBG i LBO, `api_ril.php`: `[{imeLekara, prezimeLekara, nazivs, ustanova}]` (prema kodu sajta). **08.12.2026 ne radi ni na rfzo.rs:** i za prave podatke korisnika (virtuelna knjižica) sajt vraća svoju početnu stranicu (HTML, 45 KB), a dijalog sajta ostaje otvoren. Verovatno uzrok: overa i bolovanja šalju `X-API-Secret`, a `proveraRil` ne. Aplikacija ključ ne koristi; prikazuje „RFZO trenutno ne daje ovaj podatak“ sa linkom na eUpravu (institucije/16). Proveriti povremeno da li je RFZO popravio.
- Polisa: UOS „Osnovna pretraga“ (udruzenjeosiguravaca.rs:9595, ASP.NET), datum nezgode = danas, registarska oznaka, slika `InfocenterBasicSearch1_imgCaptcha`. Odgovor je nova stranica; nije viđen (treba saobraćajna).
- Parking: parking-servis.co.rs/edpk (Vue), polje `input[name=fine]`, XHR `/edpk`: `{fines:[{zone, street, streetNumber, price, paymentDeadline…}]}`. Cloudflare Turnstile prolazi i u skrivenom web view-u (provereno 08.12.2026 sa izmišljenom oznakom). 422 `captcha_failed` vodi korisnika na sajt. Samo Beograd.
- Za testiranje: `--start-checks` (sam potvrdi karticu i pokrene sve), `--demo --check-sample` (nule umesto podataka), `--show-check-results` (primeri odgovora), `--demo-medical`. `EIS_CHECK_LOG=1` ispisuje poruke stranica na stderr, `EIS_CHECK_SHOW=<id>` prikazuje stranicu te provere. Debug build ne vidi čitač (nema entitlement), za pravu karticu koristiti `dist/eIsprava.app`.

### Provera kazni: urađeno u v2.38.0 (besplatno, odluka 08.12.2026)

Ekran „Provera kazni“ u grupi „Moja lična karta“. Od v2.40.0 (odluka korisnika 08.12.2026, „skriven sajt“) registar neplaćenih kazni Ministarstva pravde (rnk.sipres.sud.rs) radi u nevidljivom web view-u (`HiddenPage`, 1x1, alpha 0). Korisnik vidi samo nativni ekran: karticu, potvrdu „Ovo je moja lična karta“, sliku sa zbirom (captcha), polje za zbir i rezultat. Korisnik je rekao da ga stranica unutar aplikacije zbunjuje i da ne izgleda automatizovano.

- Tok: `bridgeScript` (document start) šalje aplikaciji sliku captcha (canvas toDataURL, svaki put kada se `src` promeni) i odgovor XHR-a `RNKSearch`; `fillScript` (document end) upiše ime, prezime i JMBG; `submitScript` upiše zbir i klikne Pretraga. Rezultat parsira `FinesRegister.parse`.
- `dataOrders` daje predmete: `COURT_NAME`, `CASE_NUMBER`, `EVENT_NAME`, `DATE_CREATED`.
- PIN se ne traži od v2.40.0. Umesto njega korisnik potvrđuje da je kartica njegova; pretraga za drugu osobu je kažnjiva (čl. 146 KZ). Druga kartica u čitaču odmah prekida pretragu.
- Demo za snimke ekrana: `--demo --show-fines --show-fines-result=question|clean|found`.
- Automatska pretraga bez captcha nije moguća i ne pravi se: registar nema javni API, a zaobilaženje captcha se ne radi.
- Polja registra (Angular, PrimeNG): `idFIRST_NAME`, `idLAST_NAME`, `idIDENTIFICATION_NUMBER` (id je na omotaču maske, polje je unutra). Ako sud promeni sajt, popraviti `FinesRegister.fillScript` u Fines.swift.
- Bez kolačića i keša (nonPersistent). Uplatnice se otvaraju na sajtu registra u pregledaču.
- Na istom ekranu (v2.38.1): eUprava usluge MUP-a „Pregled saobraćajnih prekršaja“ (`/usluge/01038?isNew=True`, sa kaznenim poenima) i „Izjašnjenje o upravljanju vozilom“ (`/usluge/01019?isNew=True`), pravilo o pola kazne u 8 dana (čl. 173 ZOP) i kazne za parking. Bez `?isNew=True` eUprava javlja da stranica ne postoji.
- Latinica i ćirilica daju isti odgovor registra (provereno na pravoj kartici 08.12.2026), pa se imena šalju kako pišu na kartici i izbor pisma je uklonjen.
- v2.39.0: rezultat pretrage aplikacija čita iz odgovora registra (XHR na `api/Administration/RNKSearch`, skripta `bridgeScript`): `"Disallowed"` znači pogrešan zbir, `data` su neplaćene stavke (`COURT_CASE_ADDED_NAME` je sud), 429 znači previše pretraga. Pravi odgovor sa stavkama još nije viđen; proveriti na kartici sa kaznom.
- v2.39.0: put bez PIN-a („Ne znam PIN“) uz potvrdu korisnika da je kartica njegova (odluka korisnika 08.12.2026).
- Potpuno automatska pretraga (aplikacija sama rešava zbir sa slike) se ne pravi: to je zaobilaženje zaštite registra od automatskih upita.
- Snimci ekrana: `--demo --show-fines` (pre PIN-a) i `--demo --show-fines --show-fines-search` (registar sa upisanim demo podacima).

### Evidencija članova: urađeno u v2.25.0, dorađeno u v2.26.0 (paket Poslovni)

Za teretane, klubove i biblioteke: posle očitavanja dugme „Unesi korisnika“, aplikacija prepoznaje novog i postojećeg korisnika, beleži dolaske i prikazuje tabelu sa slikama, pretragom, filterima i statistikom. JMBG se ne čuva, korisnik se prepoznaje po njegovom otisku (SHA-256).

- Nazivi promenjeni u v2.26.0: „Korisnici“ u „Evidencija članova“, „Obrasci“ u „Obrasci za firme“. Dolazak postojećeg člana se beleži sam dok je ekran otvoren; nova osoba samo klikom (pristanak).

### Usluge za firme: urađeno u v2.23.0 (ekran „Obrasci“, paket Poslovni)

Sve koriste podatke koje aplikacija već čita sa lične karte. Kasnije, po povratnim informacijama: tačan raspored polja iz stvarnih obrazaca auto škola i portala za sezonske poslove.

- **Identifikacija stranke (sprečavanje pranja novca):** obrazac sa podacima, fotografijom, datumom i vremenom identifikacije, za menjačnice, agencije za nekretnine, računovođe, advokate, zalagaonice i prodavce vozila. Zakon o sprečavanju pranja novca traži da čuvaju te podatke.
- **Otkupni list:** otkup zlata, sekundarnih sirovina i polovne robe, gde se upisuju podaci prodavca.
- **Pristupnica za člana:** teretane, sportski klubovi, udruženja, biblioteke (podaci člana, saglasnost za obradu podataka).
- **Prijava kandidata za auto školu:** podaci kandidata poređani kao u obrascu za prijavu.
- **Sezonski i povremeni poslovi:** podaci radnika za prijavu na portalu za sezonski rad i ugovor o privremenim i povremenim poslovima.
- **Komisiona prodaja vozila:** ugovor za auto placeve (vlasnik daje vozilo placu na prodaju), uz saobraćajnu.

## Fakture i paušal (istraživanje 06. i 07.12.2026; prvi deo urađen u v2.33.0)

### TODO: fakture i paušal (odluka korisnika 07.12.2026: praviti sve što je nađeno)

- [x] Faktura, predračun, avansni račun, knjižno odobrenje, ponuda, otpremnica, narudžbenica i prijemnica u PDF-u, sa napomenom o PDV-u za paušalce (član 33). Spisak obaveznih elemenata potvrditi sa knjigovođom.
- [x] Status: nacrt, izdata, plaćena, delimično plaćena, kasni, stornirana. Ponuda i predračun u fakturu ili avans jednim klikom, avans se odbija u konačnoj fakturi.
- [x] Brojevi po godini i vrsti dokumenta, sa sopstvenim formatom (`{n}/{yyyy}`).
- [x] IPS QR kod za plaćanje na fakturi (NBS standard, bez interneta).
- [x] Kupac sa lične karte (fizičko lice, bez JMBG-a na fakturi), pravno lice sa proverom PIB-a, strani kupci sa VAT brojem.
- [x] Valute RSD, EUR, USD, CHF, GBP; srednji kurs NBS na dan prometa jednim klikom.
- [x] Faktura na srpskom (ćirilica ili latinica) i engleskom.
- [x] Logo i podrazumevana napomena.
- [x] Priloženi dokumenti uz fakturu, šalju se u istom mejlu i idu u paket za knjigovođu (v2.34.0).
- [x] Kvalifikovani potpis: dugme „Potpiši ličnom kartom“ šalje PDF na ekran Potpiši dokument.
- [x] Slanje mejlom preko programa Mail (`NSSharingService`), sa PDF-om u prilogu.
- [x] Ponavljajuće fakture: nacrt nove fakture na dan ponavljanja, uz obaveštenje.
- [x] Knjižno odobrenje i storno.
- [x] Faktura iz postojećih tokova (v2.34.0): dugme „Napravi fakturu“ na radnom nalogu, rent-a-car ugovoru, najmu vozila, komisionoj prodaji, zakupu, kupoprodaji stvari i vozila, i „Napravi fakturu za članarinu“ u evidenciji članova.
- [x] Opomena za neplaćenu fakturu: obaveštenje dan posle roka i gotov mejl za klijenta.
- [x] Baza kupaca: istorija dokumenata po kupcu, pretraga, nova faktura iz kupca.
- [x] Katalog proizvoda i usluga (Magacin): jedinica mere, šifra, bar kod, cena, uvoz i izvoz CSV.
- [x] Vodič „Kako se otvara eFaktura“ na ekranu eFaktura, sa upozorenjem da se tip korisnika ne može promeniti (v2.34.0).
- [x] Slanje fakture u SEF (UBL 2.1, API ključ, demo okruženje kao opcija); broj iz SEF-a i status se vraćaju u aplikaciju. Pre slanja provera da li je kupac na eFakturi.
- [x] Provera pre slanja: PIB i matični broj kupca, datumi, stavke, strani i fizički kupci, broj ugovora.
- [x] Praćenje statusa svakih 30 minuta, sa obaveštenjem kada kupac prihvati ili odbije.
- [x] Otkazivanje (pre prihvatanja) i storno (posle prihvatanja) iz same fakture.
- [x] **Ulazne fakture:** provera svakih 30 minuta, obaveštenje za svaku novu i 3 dana pre isteka roka od 15 dana; prihvatanje, odbijanje sa razlogom i PDF iz aplikacije.
- [x] Izdata faktura sama ide u KPO i u limite.
- [x] KPO knjiga se vodi sama iz izdatih faktura, uz ručni unos; devize po kursu sa dokumenta.
- [x] Izvoz KPO u PDF i Excel (CSV).
- [x] Limiti 6 miliona (kalendarska godina) i 8 miliona (365 dana) sa trakama, grafikom po mesecima i preporukom iznad 80%.
- [x] Obaveštenje na Mac-u na 80%, 90% i 100% limita, jednom po pragu (v2.34.0).
- [x] Uplatnice sa IPS QR kodom (šifra 253) za svaki mesec iz podataka sa rešenja, u PDF-u, sa oznakom „plaćeno“.
- [x] Unos iznosa, računa i poziva na broj sa rešenja.
- [x] Arhiva rešenja i dokumenata firme (v2.34.0).
- [x] Uputstvo kako se rešenje preuzima sa ePoreza (v2.37.0, dugme na ekranu Porezi).
- [x] Podsetnik 7 dana pred rok i na dan roka (15. u mesecu), sopstveni rokovi (komunalna taksa i drugo) sa podsetnikom.
- [x] Nalog za plaćanje sa QR kodom i spiskom šifara plaćanja.
- [x] Sačuvani primaoci za naloge i PDF naloga (v2.34.0).
- [x] Test samostalnosti (9 kriterijuma); kriterijum 6 se popunjava iz faktura.
- [x] Kalkulator poreza i doprinosa sa stopama koje se menjaju.
- [x] Spisak šifara plaćanja sa pretragom (zvanična NBS lista).
- [x] Pregled: prihod po mesecima, neplaćene fakture, rokovi u narednih 30 dana, ulazne eFakture koje čekaju.
- [x] Elektronska arhiva (ekran Arhiva): rešenja, APR izvodi, ugovori, izvodi, sopstveni dokumenti; pretraga, kategorije, rok čuvanja kao predlog (v2.34.0). Rokove po zakonu potvrditi sa knjigovođom.
- [x] Preporuke iz pravila, bez slanja podataka napolje (blizina limita, kupac preko 70% prihoda, faktura koja kasni, rešenje koje nije upisano).
- [x] Više firmi u jednoj aplikaciji, svaka sa svojim dokumentima, kupcima, brojevima i KPO knjigom.
- [x] Paket za knjigovođu: folder sa KPO (PDF i CSV), spiskom dokumenata i PDF-om svakog izdatog dokumenta za godinu.
- [x] Paket za knjigovođu po godini, kvartalu ili mesecu, sa ulaznim eFakturama, prilozima i dokumentima iz arhive (v2.34.0).
- [x] Više tekućih računa, jedan izabran za fakturu i QR kod.
- [x] Otpremnica iz fakture; ponuda koja postaje faktura.
- [x] Narudžbenica dobavljaču, prijemnica iz narudžbenice.
- [x] Magacin: prijemnica, normativi, stanje i vrednost zalihe, upozorenje ispod minimuma, skidanje sa stanja pri fakturisanju.
- [x] Ugovori sa kupcima i podsetnik 30 i 7 dana pred istek.
- [x] Sati rada po klijentu, faktura iz neplaćenih sati, izveštaj u CSV.
- [x] Članarine: mejl člana i podsetnik mejlom preko programa Mail (v2.34.0). Automatsko slanje bez klika traži server (vidi „uz dodatni uslov“).

### TODO: uz dodatni uslov (odobrenje države, server ili posebna odluka)

- [x] Cene paketa (odluka korisnika 07.12.2026, v2.36.0): Besplatno (čitanje, prikaz, štampa, PDF, kopiranje), Lični 1.990, Paušal 5.990 (Lični i Paušal), Poslovni 5.990 (Lični i alati za firme, bez Paušala), Sve 8.990 (Lični, Paušal i Poslovni). Popust za više računara važi za Poslovni i Sve. Worker treba deploy-ovati da bi novi paket „sve“ mogao da se izda.
