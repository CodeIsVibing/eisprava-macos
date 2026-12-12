# Roadmap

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

## Faza 3: prijava u Safari-ju, Chrome-u i Brave-u (CryptoTokenKit), urađeno u v2.1.0

Cilj: lična karta radi u svim pregledačima, bez Firefox-a, preko sistemskog drajvera za karticu (CryptoTokenKit ekstenzija u aplikaciji).

**Provereno 29.11.2026:** ad-hoc potpisana ekstenzija tipa `com.apple.ctk-tokens` se registruje (`pluginkit`) i macOS je prikazuje pod „SmartCard Drivers“ (`system_profiler SPSmartCardsDataType`). Plaćen nalog nije potreban. Ekstenzija mora biti sandboxed, sa `com.apple.security.smartcard` pravom.

Plan, po uzoru na srb-id-pkcs11 (`src/smart-card/Card.zig`):

1. `TKSmartCardTokenDriver` prepoznaje karticu po ATR-u (Gemalto ATR-ovi iz `Card.swift`).
2. Token čita sertifikate: izbor PKCS#15 aplikacije (`A0 00 00 00 63 50 4B 43 53 2D 31 35`), fajlovi `71 02` i `71 03`, zlib posle 6 bajtova zaglavlja.
3. Za svaki sertifikat objaviti `TKTokenKeychainCertificate` i `TKTokenKeychainKey` (RSA, auth i sign).
4. PIN: `TKTokenSession` traži PIN preko sistemskog dijaloga, VERIFY `00 20 00 80` sa PIN-om dopunjenim nulama na 8 bajtova.
5. Potpis: MSE SET `00 22 41 B6` (`80 01 <alg> 84 02 <ključ>`), pa PSO `00 2A 9E <p2>` sa Le 256. Identifikatori ključeva se čitaju iz PKCS#15 indeksa, kao u srb-id-pkcs11.
6. Test: TLS prijava na eid.gov.rs u Safari-ju sa pravom karticom.

Stanje 29.11.2026: drajver radi do koraka 3 na pravoj kartici (`security list-smartcards` i `sc_auth identities` vide token i identitet). Korak 6: prijava sa PIN-om na eid.gov.rs u Chrome-u potvrđena 07.12.2026, u Safari-ju isto veče (bez PIN-a, jer je kartica ostala otključana posle Chrome-a). Brave čeka proveru. Otvoreno: kartica ostaje otključana dok je u čitaču, pa svaki program na Mac-u može da se prijavi njom bez PIN-a; odluka o ponovnom traženju PIN-a čeka korisnika. Isto veče nađeno i ispravljeno (v2.37.2): posle ažuriranja dok je kartica u čitaču, ctkd traži token po instanceID, a drajver to nije podržavao (greška -7), pa pregledači nisu dobijali ključ dok se kartica ne vrati.

Važno: `NSExtensionPrincipalClass` ne sme biti u Info.plist ekstenzije. Sa njim ctkd pokrene ekstenziju, ali nikad ne pozove `createToken` („cannot handle token“).

Nova kartica (ATR "SCE 8.0-C2V0") ima samo jedan sertifikat (7102, autentifikacija) i jedan ključ (6005).

## Prodaja i licenca (odluke od 01.12.2026; licenca i proba urađeni u v2.21.0)

- Jedna aplikacija za sve. Plaćene funkcije otključava licencni ključ; nema posebnih verzija programa.
- **30 dana besplatno**, sa svim funkcijama, bez kartice za plaćanje. Obavezno za svakog novog korisnika.
- Posle probe besplatno zauvek ostaju čitanje, prikaz, štampa i PDF. Aplikacija nikome ne prestaje da radi usred posla.
- **Paketi i cene (odobreno 02.12.2026):**

  | Paket | Cena | Sadrži |
  |---|---|---|
  | Besplatno | 0, zauvek | čitanje svih kartica, prikaz, štampa, PDF, kopiranje |
  | Lični | 1.990 din godišnje, 1 računar | + prijava na eUpravu jednim klikom, potpis dokumenata sa pečatom, provera potpisa, ugovori, PIN i podsetnik pred istek sertifikata |
  | Poslovni | 5.990 din godišnje po računaru | + štampa odmah po čitanju kartice, prijava gosta (eTurista), potpis više dokumenata odjednom, lista očitanih i izvoz u Excel, račun na firmu (eFaktura) |

  Popust na količinu (Poslovni): 3 do 4 Mac-a 10%, 5 do 9 Mac-ova 20%, 10 i više 30%.
- **Email sa ključevima posle kupovine:** šablon je gotov (`worker/src/license-email.js`): jedan email, ključevi grupisani po paketu, uz opis šta paket sadrži, uputstvo za aktivaciju i pregled porudžbine sa popustom. Umesto spiska funkcija, svaki paket ima dugme ka stranici o paketima. Naslov: „<ime> · Vaši licencni ključevi“. Probni primerak: zaštićena ruta `/licenca-pregled` (ključ u ~/Documents/kredencijali). Pre prodaje: slanje sa QoC domena (Cloudflare Email Sending), ne sa dynamiczenpath.com.
- Za vreme testiranja sve ostaje javno (odluka 01.12.2026). Pre naplate: izvorni kod u novi privatni repozitorijum. Postojeći javni repozitorijum ostaje za gotove verzije i `install.sh`, jer instalirane aplikacije proveravaju ažuriranja baš tamo (GitHub API bez prijave ne vidi privatne repozitorijume).
- **Automatsko godišnje produženje (pitanje 06.12.2026):** tehnički moguće ako Raiffeisen u ugovoru o internet prodaji odobri čuvanje kartice (tokenizacija) i naplatu koju pokreće prodavac (merchant initiated, recurring). Javna dokumentacija Raiffeisen Srbije to ne opisuje, pa se potvrđuje u razgovoru sa bankom. Uz to: jasan pristanak kupca pri prvoj kupovini, obaveštenje mejlom pre svake naplate i otkazivanje jednim klikom na „Moja licenca“. Rezerva bez banke: podsetnik 30 i 7 dana pre isteka sa linkom za plaćanje.
- Naplata: Raiffeisen banka, internet plaćanje karticama (korisnik ima poslovni račun, nabavlja ugovor i tehničku dokumentaciju). Za sada prodaja samo u Srbiji, u dinarima. Prodavac: Queen of Compass (paušalac), podaci QoC na stranici i računima. Stranica za kupovinu u početku na QoC domenu.
- Sve automatski (Cloudflare Worker): cena sa popustom na količinu se računa pre plaćanja, posle uplate se šalje licencni ključ, fiskalni račun i po potrebi eFaktura. Godišnja pretplata preko ponavljajućeg plaćanja sačuvanom karticom (Raiffeisen to navodi među funkcijama; potvrditi u ugovoru sa bankom) ili, rezervno, podsetnik sa linkom za plaćanje pred istek.
- **Zaštita probe (v2.23.0):** početak probe čuva server po Mac-u, pa ponovna instalacija, brisanje podešavanja i „Ukloni aplikaciju“ ne daju novu probu. Bez ijednog odgovora servera proba traje 2 dana (lokalno, može se obnoviti brisanjem podešavanja na Mac-u koji nikad ne dođe do servera; prihvaćeno). Vreme se ne vraća ispod poslednjeg odgovora servera. Novi Mac dobija novu probu (namerno, proba je po Mac-u).
- **Uklanjanje aplikacije (v2.23.0):** `POST /licenca/obrisi` oslobađa ključ, označava Mac kao uklonjen (`removed` u `/licenca/uredjaji`) i šalje obaveštenje na adresu TO. Potvrda kupcu na njegovu adresu čeka Email Sending sa QoC domena (Email Routing šalje samo na verifikovanu adresu).
- Povraćaj novca ne postoji: zamenjuje ga 30 dana probe, a pretplata se može otkazati pre isteka probe.
- **Licenca u aplikaciji (v2.21.0):** Worker (`worker/src/license.js`, KV `LICENSES`) beleži prvi dan probe po Mac-u (otisak IOPlatformUUID), aktivira i odjavljuje ključeve (jedan ključ, jedan Mac) i vraća odgovor potpisan Ed25519 ključem; aplikacija ga proverava ugrađenim javnim ključem, pa radi i bez interneta, a proverava se jednom dnevno. Privatni ključ i admin ključ su u ~/Documents/kredencijali (`Citac-licne-karte-licenca-privatni-kljuc.pem`, `Citac-licne-karte-worker-admin-kljuc`). Pregled svih Mac-ova (prvi dan probe, poslednje javljanje, model, macOS, verzija, paket, proba u toku ili istekla): `POST /licenca/uredjaji` sa istim zaglavljem `x-admin-key` (od v2.22.0). Do izrade naplate ključevi se izdaju ručno: `POST /licenca/izdaj` sa zaglavljem `x-admin-key` i telom `{"pkg":"licni"|"poslovni","count":1,"send":true}` (send šalje email sa ključevima vlasniku).
- Sistemski drajver za prijavu (Safari, Chrome, Brave) ostaje besplatan i posle probe: ekstenzija je u sandbox-u i ne vidi licencu aplikacije bez App Group-a, koji ad-hoc potpis ne garantuje.

### TODO za prodaju

- **Objasniti korisniku kako radi fiskalizacija preko odobrenog ESIR-a** (virtuelni PFR Poreske uprave, ESIR sa API-jem, šta se dešava pri svakoj prodaji), pre nego što se pravi.

- **Fiskalni račun za svaku prodaju građanima**, elektronski, poslat mejlom. Sopstveni ESIR bi morao da prođe odobrenje Poreske uprave; jednostavnije je odobreni ESIR sa API-jem (na primer po računu, uz virtuelni PFR Poreske uprave). Razdvojiti fizička lica (fiskalni račun) i firme/preduzetnike (račun sa PIB-om kupca i eFaktura). Šemu potvrditi sa knjigovođom.
- **eFaktura (SEF) automatski za firme** preko SEF API-ja (API ključ iz SEF naloga QoC).
- **Stranica sa opisom paketa** (sekcije `#paket-licni` i `#paket-poslovni`): na nju vode dugmad „Šta sadrži paket …“ iz emaila sa ključevima. Adresa je u `worker/src/license-email.js` (`PACKAGES_URL`), sada privremeno queenofcompass.com/eisprava/.
- **Stranica za kupovinu** sa uslovima korišćenja, politikom privatnosti i pravilima o povraćaju novca (banka to traži pre odobrenja internet prodaje).
- **Stranica za kupce „Moja licenca“: urađeno u v2.27.0** (GET /licenca na Worker-u): pregled ključa i oslobađanje ključa sa Mac-a. Ključ je dokaz vlasništva, kao u aplikaciji. **Promena email adrese naloga čeka slanje mejla kupcima:** Email Routing (`send_email`) šalje samo na proverenu adresu (TO). Treba Cloudflare Email Service (slanje na bilo koju adresu) ili drugi servis; isto treba i za automatsko slanje ključeva posle kupovine.
- **Slanje mejlova ide preko servera Queen of Compass, ne preko dynamiczenpath.com (odluka 06.12.2026).** Server QoC već šalje mejlove SMTP-om (`mail.queenofcompass.com:587`, PHPMailer, lozinka u `private/mail-config.php`), i to na bilo koju adresu, pa rešava i slanje ključeva kupcima. Način povezivanja Worker-a sa serverom čeka odluku.
- **Adresa za podršku kupcima:** eisprava@queenofcompass.com (sanduče još ne postoji, pravi se u panelu hostinga).


## Zaštita programa i imena (TODO, 06.12.2026)

Redosled je bitan: domeni i ugovor o pravima pre prve prodaje, žig pre veće reklame.

1. **Domeni eisprava.rs i eisprava.com** (oba slobodna 06.12.2026). Registrovati odmah, pre nego što ime ode u javnost. Jedan registrar za sve (vidi odluku za Venitia domene).
2. **Ko je vlasnik programa.** Kod piše Bojan lično, a prodavac je Queen of Compass (Irena, paušal). Bez pisanog ugovora autorska prava ostaju autoru, pa QoC prodaje tuđi program. Pre prve prodaje: ugovor o licenci (ili prenosu imovinskih autorskih prava) između autora i QoC, sa podelom prihoda i pravom na buduće verzije (Windows, Android).
3. **Žig „eIsprava“** kod Zavoda za intelektualnu svojinu RS: verbalni znak, a kad bude logo i kombinovani. Klase 9 (softver) i 42 (softver kao usluga, razvoj), po potrebi 35. Pre prijave pretraga baze žigova Zavoda i WIPO Global Brand Database, i provera da ime ne liči na državne servise tako da izazove zabunu (eUprava, eID). Takse proveriti u važećoj tarifi Zavoda. Za tržišta van Srbije kasnije međunarodna prijava (Madridski sistem).
4. **Autorsko pravo** nastaje samim stvaranjem programa. Dodatni dokaz datuma: deponovanje kod Zavoda (evidencija autorskih dela) ili datirani git tagovi i GitHub release-ovi, koji već postoje.
5. **Izvorni kod u privatni repozitorijum** pre naplate (vidi „Prodaja i licenca“).
6. **Uslovi korišćenja (licencni ugovor za kupce):** zabrana dekompajliranja i deljenja ključeva, ograničenje odgovornosti (nije zvanični softver MUP-a ni RFZO-a, ugovori i obrasci su šabloni, nisu pravni savet), pravo na prestanak licence pri zloupotrebi. Isti tekst i na stranici za kupovinu.
7. **Tuđe licence:** Baš Čelik (MIT) i srb-id-pkcs11 (javno dobro) ostaju navedeni u aplikaciji i u LICENSE-THIRD-PARTY.txt.
8. **Advokat:** potvrditi da su zamena za SmartBox (ePorezi) i čitanje protokola kartica dozvoljeni kao interoperabilnost, i pregledati uslove korišćenja i ugovor autor–QoC.

## Šifra delatnosti (odluka čeka knjigovođu, 06.12.2026)

- Prodaja licenci sopstvenog programa je **58.29 Izdavanje ostalog softvera**. 62.01 (od 2027. 62.10) je programiranje po narudžbini za klijente, što ovde nije slučaj.
- U APR se upisuje samo pretežna delatnost. Ostale delatnosti se obavljaju i bez upisa, osim onih za koje zakon traži dozvolu. QoC zato ne mora odmah da menja ništa u APR-u.
- Pretežna delatnost QoC je 74.10 i od nje zavisi paušal. Ako prodaja programa postane glavni prihod, menja se pretežna delatnost na 58.29, a sa njom i iznos paušala. Ovo proceniti sa knjigovođom pre početka prodaje.
- Od 1.1.2027. važi nova klasifikacija (KD 2025, Uredba „Sl. glasnik RS“ 91/2026). APR sam usklađuje šifre bez zahteva i naknade. U januaru 2027. proveriti u APR-u koja je nova šifra dodeljena umesto 74.10.

## Naziv aplikacije na PDF-u i štampi (TODO, odluka korisnika 12.12.2026)

- [ ] Kada sajt bude gotov, izmeniti dizajn PDF-a i štampe kartice (`PrintPage.swift`) tako da negde stoji naziv projekta „eIsprava“, po mogućstvu uz adresu sajta. Sada izveštaj ima samo naslov „Čitač … : štampa podataka“ i napomenu u dnu.

## Sajt: pitanja i odgovori (TODO, odluka korisnika 07.12.2026)

Spisak pitanja za stranicu pomoći na sajtu. Svako pitanje ima odgovor za kupca i, gde treba, napomenu šta je provereno.

- **Prijava ličnom kartom u Chrome-u, Brave-u ili Safari-ju javlja „Greška“ na eid.gov.rs („Prijavljivanje elektronskim sertifikatom nije uspešno“), a u Firefox-u radi.**
  Odgovor: izvadite karticu iz čitača i ubacite je ponovo, sačekajte da eIsprava prikaže podatke, zatvorite pregledač sa ⌘Q i otvorite ga, pa probajte opet. Ako se u eIspravi na ekranu kartice vidi narandžasta poruka o prijavi u pregledaču, uradite isto.
  Uzrok (07.12.2026): ažuriranje aplikacije dok je kartica u čitaču gasi sistemski drajver kartice. macOS je karticu zadržavao na spisku, a drajver posle ponovnog pokretanja nije umeo da je učita, pa pregledač nije dobijao ključ. Ispravljeno u v2.37.2 (drajver sam pronađe karticu u čitaču). Provereno: `security export-smartcard` posle instalacije, i prijava u Safari-ju posle instalacije bez vađenja kartice (07.12.2026, drajver je sam ponovo učitao karticu). Pitanje ostaje na spisku dok se to ne potvrdi kod više korisnika.
  Ostali razlozi iste greške: zaboravljen PIN ili odbijen prozor za PIN, izabran pogrešan sertifikat, pregledač otvoren pre ubacivanja kartice, kartica bez sertifikata (zdravstvena knjižica, saobraćajna).
- **Mogu li svojom ličnom kartom da radim u eFakturi (SEF) za firmu čiji nisam vlasnik?**
  Odgovor: da, ako vas firma doda za korisnika. Firmu prvi put registruje zakonski zastupnik upisan u APR (kod preduzetnika vlasnik radnje), svojom karticom. Posle toga on u eFakturi, u podešavanjima, dodaje druge korisnike, koji se prijavljuju svojim karticama. Ovlašćenja se dodeljuju u SEF administratorskom modulu. Prijava na eUpravu i druge lične servise radi svakom ko ima ličnu kartu sa sertifikatom, bez veze sa firmom.
  Proveriti pre objave: tačne korake dodavanja korisnika iz korisničkog uputstva za SEF Admin modul (efaktura.gov.rs).

## YouTube kanal eIsprava (TODO, 06.12.2026)

Kanal sa uputstvima, da se korisnici snađu bez pitanja. Svi snimci ekrana idu iz `--demo` režima (izmišljeni podaci), nikad sa prave kartice.

- **Dugi videi (5 do 15 min):**
  - Instalacija i prvo pokretanje (Terminal, lozinka, prva kartica).
  - Pregled cele aplikacije za 10 minuta.
  - Paketi: šta daje Besplatno, šta Lični, šta Poslovni, i kome šta treba.
  - Po jedan video za svaku sekciju: Kartica u čitaču, Promena PIN-a, Potpis u oblaku, Prijava na portale (eUprava, ePorezi bez SmartBox-a), Ugovori, Proveri potpis, Potpiši dokument, Obrasci za firme, Prijava gosta (eTurista), Upiši u formu, Evidencija vozila (radni nalog, podsetnik za registraciju), Evidencija članova (članarina, dolasci), Podešavanja > Podaci (rezervna kopija, dnevnik), Licenca.
  - Po branši: teretane i klubovi, hoteli i apartmani, rent-a-car, auto servisi i placevi, menjačnice i AML obveznici, knjigovođe.
- **Kratki videi (15 do 60 s, 9:16):** jedna funkcija ili jedan savet po videu (kopiranje JMBG-a klikom, štampa odmah po čitanju, ⌃⌥V, potpis PDF-a za 10 sekundi, podsetnik za istek lične karte). Isti snimci idu i na Instagram i TikTok (skill `reels-creator`).
- **Povezivanje:** link ka videu iz aplikacije (vodič „Šta mi treba?“, `.help` tekstovi), sa stranice za kupovinu i iz emaila sa ključevima.

## Pronalaženje kupaca (TODO, 06.12.2026, pravno ograničeno)

Ideja korisnika: sistem koji svakog dana uzima nove firme iz javnih registara i šalje im ponudu emailom.

- **Pravno ograničenje:** Zakon o elektronskoj trgovini traži prethodni pristanak primaoca za komercijalne poruke emailom (kazna do 100.000 din za pravno lice, 20.000 za preduzetnika; vidi istraživanje u projektu Find Me Clients). Automatsko slanje ponude bez pristanka zato ne ide. Preduzetnici su fizička lica, pa je i njihov email zaštićen ZZPL-om.
- **Javni registri:** masovno preuzimanje podataka sa APR pretrage može da krši uslove korišćenja. Proveriti otvorene podatke (data.gov.rs) i plaćene APR usluge za spisak novoosnovanih firmi.
- **Odluka korisnika (06.12.2026):** Claude pravi spiskove firmi sa emailom i brojem telefona, korisnik ih zove, a email sa ponudom ide samo onima koji u razgovoru pristanu. Alat: postojeći Find Me Clients (websites/web-aps/find-me-clients, gosom scraper sa Google Mapa + email sa sajta firme), branše iz sekcije YouTube („Po branši“). Pristanak se beleži u spisku (datum, ko je pristao).
- **Ranija verzija predloga:** dnevni spisak novih firmi po branšama kojima aplikacija koristi; prvi kontakt telefonom, ponuda emailom tek uz pristanak (isti tok kao Find Me Clients, websites/web-aps/find-me-clients). Uz to kanali bez pristanka po zakonu: YouTube, oglasi, SEO stranica, saradnja sa knjigovođama (oni osnivaju firme i preporučuju programe), uz proviziju po prodatoj licenci.
- **Ne mešati sa slanjem mejlova kupcima** (ključevi posle kupovine, promena email adrese): to su transakcioni mejlovi i za njih treba servis za slanje sa QoC domena, vidi „TODO za prodaju“.

## TODO

- **Promena vlasnika licence (dogovoreno 01.12.2026):** nalog je email adresa, licence (broj Mac-ova) pripadaju nalogu. Prenos licence na drugi Mac radi korisnik sam (odjava starog Mac-a). Promena email adrese naloga uz potvrdu sa obe adrese, na web stranici za kupce, ne u aplikaciji. Popust na količinu se računa po nalogu. Pravi se zajedno sa licencama.
- **Odluka (01.12.2026): lista očitanih se ne čuva duže od jednog dana.** Opcija „čuvaj 30 dana“ se ne pravi (tuđi lični podaci na Mac-u, mala korist; za čuvanje postoji izvoz u CSV).
- **Slanje ugovora kupcu mejlom iz aplikacije: ne radi se** (odluka 02.12.2026: veći rizik od koristi, ugovor sadrži JMBG i adresu).
- **Novo ime aplikacije: odlučeno 06.12.2026, eIsprava** (vidi vrh ovog fajla). Istorija izbora: korisnik je želeo ime u stilu „eŠalter“. Slobodni i bez upotrebe u Srbiji (02.12.2026): **ePult** (epult.rs slobodan, epult.com zauzet), **eIsprava** (.rs i .com slobodni), **eLična** (elicna.rs, elična.rs i elicna.com slobodni), mojŠalter (.rs i .com slobodni). Otpada ePečat (državni „e-Pečat u klaudu“). Kandidat „eŠalter“ (korisniku se dopada, još razmišlja). Provereno 02.12.2026: esalter.rs i ešalter.rs su slobodni, ali „eŠalter“ je već naziv državnog servisa Republičkog geodetskog zavoda (esalter.rgz.gov.rs), a esalter.com od 09.2026. koristi hrvatski servis za poreske obrasce. Rizik od zabune sa državom i spora oko imena.
  - **Novih 20 kandidata (06.12.2026, domeni provereni whois-om; ✓ slobodan, ✗ zauzet):** eOčitaj (.rs ✓ .com ✓), Očitaj (✓ ✓), Očitano (✓ ✓), ČipČitač (✓ ✓), SveUČipu (✓ ✓), eČip (✓ ✗), Čipko (✓ ✗), Šalterko (✓ ✓), Šalter24 (✓ ✓), BrziŠalter (✓ ✓), LakiŠalter (✓ ✓), eProzorče (✓ ✓), eŠtambilj (✓ ✓), Štambilj (✓ ✗), eČinovnik (✓ ✓), eKartoteka (✓ ✓), eUpisnik (✓ ✓), eIspis (✓ ✓), Ispravko (✓ ✗), Idento (✓ ✗). Otpali zbog zauzetog .rs: eKartica, MojaKartica, eČitač, Kartomat, Čitko, Identa, eBiro. Slobodan domen ne znači slobodno ime: pre odluke proveriti žigove (Zavod za intelektualnu svojinu) i prodavnice aplikacija.

- Opis na hover: urađeno u v2.21.0. Novi ekrani dobijaju `.help(...)` za svako dugme i polje.

## Sledeće funkcije

### Zakazivanje lične karte i pasoša: izgrađeno u v2.44.0, živi test predstoji (odluka korisnika 11.12.2026)

**Stanje v2.44.0:** `Booking.swift` (motor: skrivena stranica, skripta `BookingScript`, čekanje na XHR odgovore) i `BookingView.swift` (ekrani u temi aplikacije). Ulazi: stavka „Zakazivanje termina“ u bočnoj traci (Moja lična karta) i baner „Zakaži termin“ na ekranu kartice kada lična karta ističe za manje od 6 meseci ili je istekla. Članovi porodice se čuvaju u `zakazivanje-clanovi-porodice.json` (chmod 600), poslednja stanica u UserDefaults `bookingStation`.
- Probni prolaz bez rezervacije: `EIS_BOOKING_LOG=1 /Applications/eIsprava.app/Contents/MacOS/eIsprava --booking-dry-run` (prijava ličnom karticom, spisak stanica, nacrt zahteva, slobodni termini, pa povlačenje nacrta; ništa se ne rezerviše). `EIS_BOOKING_STATION=<ključ>` bira stanicu, `EIS_BOOKING_SHOW=1` prikazuje skrivenu stranicu.
- Demo ekrani: `--demo --show-booking=form|calendar|review|done`.
- Probni prolaz uživo uspeo 11.12.2026 (v2.44.7): prijava, 99 stanica, nacrt, 5 dana sa terminima, nacrt povučen. Usput ispravljeno: prijava u meniju „Moja eUprava“ (v2.44.2), dugme `#icon-3` (v2.44.3), uspavljivanje skrivene stranice tokom PIN-a (`inactiveSchedulingPolicy = .none`, v2.44.4), povlačenje nacrta sa kalendara (v2.44.5), skripta bez odgovora posle signin-oidc (rok 90 s, v2.44.6, odmah ponavljanje v2.44.8), čekanje sertifikata sa tek ubačene kartice (v2.44.7).
- Posle instalacije nove verzije sistem gasi drajver kartice: karticu izvaditi i vratiti pre testa sa PIN-om. Posle uspešnog PIN-a `--probe` vraća `nil` za brojač dok se kartica ne izvadi i vrati.
- Kalendar (v2.45.0): nedelja pon–pet iz `dayIndex` (svi dani koje je eUprava vratila, popunjen dan ima prazne `slots`). Nedelja se učitava ponavljanjem stranicinog zahteva `GET zakazivanje/api/Appointments` (`fetchDays`: isti URL i zaglavlja, `date` = ponedeljak, bez `goToFirstAvailable`), pa kalendar stranice ostaje gde jeste. Pri rezervaciji `clickDay` pomera mesec stranice (naslov meseca na stranici, ili brojanje od meseca prvog slobodnog dana) i klikće dan.
- Još nije provereno uživo: učitavanje nedelje preko `fetchDays`, rezervacija u drugom mesecu, stvarno zakazivanje (rezervacija i podnošenje) i zakazivanje za člana porodice. Posle toga ukloniti „predstoji“ iz naslova.
- Ostaje za kasnije: „Moji termini“ sa otkazivanjem i podsetnikom dan pre (Lični), uplatnica sa IPS QR kodom (iznosi i računi tek kad se pouzdano provere).

Termin kod MUP-a se zakazuje iz eIsprave. Korisnik ne vidi stranicu eUprave: usluga eZakazivanje radi skrivena (`HiddenPage`, isti obrazac kao provera kazni), a korisnik vidi samo ekrane aplikacije u njenoj temi.

- Prijava, tri načina: **lična karta** (preporučeno; skrivena stranica dobija sertifikat sa kartice preko `cardIdentity()` iz System.swift kao odgovor na zahtev za klijentski sertifikat, PIN ide kroz drajver), ConsentID (korisničko ime u aplikaciji, odobrenje na telefonu) ili korisničko ime i lozinka eID naloga (proveriti da li eZakazivanje prima ovaj niži nivo). Na Android-u kartica u web view-u nije izvesna, tamo ConsentID ili lozinka.
- Tok: prijava → za koga (ja ili član porodice, do 4) → lična karta ili pasoš → mesto (policijska uprava ili stanica) → slobodni termini u kalendaru aplikacije → potvrda.
- eUprava nema javni API. Pre izrade snimiti stvarni tok na nalogu korisnika (polja, XHR odgovori), do poslednjeg koraka bez potvrde ili sa otkazivanjem termina.
- **Snimač toka (v2.43.8):** `/Applications/eIsprava.app/Contents/MacOS/eIsprava --record-flow [adresa]` (podrazumevano euprava.gov.rs) otvara vidljiv prozor u kom se korisnik prijavljuje (i ličnom kartom: stranica dobija sertifikat sa kartice) i prolazi kroz uslugu. Beleži samo strukturu: polja (name, id, labela), dugmad, naslove, adrese i oblik XHR/fetch odgovora (ključevi i tipovi). Vrednosti, cifre od 3 i više i ime vlasnika kartice se maskiraju; tekst koji korisnik ukuca ili izabere se ne beleži. Fajl: `~/Documents/eIsprava snimci tokova/tok <vreme>.jsonl` (chmod 600), ništa se ne šalje. Snimati zakazivanje samo za sebe, bez članova porodice. Isti alat služi za svaku buduću skrivenu uslugu.
- **Prvi snimak (11.12.2026), šta je poznato:**
  - Prijava ličnom kartom u web prikazu radi: `prijava.eid.gov.rs` traži klijentski sertifikat na `prijavas.eid.gov.rs`, `cardIdentity()` ga daje, PIN ide kroz drajver. Posle toga eUprava i servicegenerator rade preko OIDC (`prijava.eid.gov.rs/oauth2/token`, PKCE).
  - Ulaz: euprava.gov.rs, usluga „eZakazivanje termina za ličnu kartu i/ili pasoš“, dugme `#execute_service` („Pokreni uslugu“) otvara `servicegenerator.euprava.gov.rs/usluga/#/novi-zahtev/...`.
  - Korak 1 „Podaci o podnosiocu“: checkbox uslova korišćenja, „Sledeći korak“. API `servicegeneratorapi.euprava.gov.rs/api/...`: `User/logged-in-user-info`, `ServicesRequest/services/<id>` (u `configuration` je JSON obrasca kao tekst).
  - Korak 2 „Popunjavanje zahteva“: „Zakazujem termin za sebe“, dugme „Dodaj“ (član porodice), izbor policijske stanice (`POST api/SmoData/value/GetSchedulingPoliceStations`, spisak je JSON u polju `smoValue`), izbor dokumenta iz `api/RegistryData` (3 opcije: lična karta, pasoš, oba). „Sledeći korak“ šalje `POST api/ServicesRequest/create-service-request` (nacrt zahteva).
  - Korak 3 „Zakazivanje“: „Zakaži termin“ vodi na `servicegenerator.euprava.gov.rs/zakazivanje/...`: `api/User/self`, `api/Locations/scheduling`, `GET api/Appointments?daySpan=…` (dani sa `timeSlots`: `startTime`, `endTime`, `isAvailable`, `isUserOwned`), polja „Izaberite organizacionu jedinicu“ i „Izaberite šalter“, dugme „Promena policijske stanice“. „Zakaži“ šalje `POST api/Appointments` (201, `numberOfAppointmentsCreated`): **termin se rezerviše već tada**. „Izmeni termin“ vodi na `zakazivanje/obrada-zahteva/promeni/...`.
  - Korak 4 „Potvrda zahteva“: pregled (podnosilac, podaci sa zahteva, rezervisan termin) i dugme „Podnesi zahtev“. Odgovor na podnošenje još nije viđen.
- **Drugi snimak (11.12.2026), tok je kompletan:**
  - Član porodice: „Dodaj“ otvara red sa poljima ime i prezime, JMBG (stranica proverava, poruka „Neispravan JMBG“) i dokument. U `serviceFormData` (JSON kao tekst) to je `ClanoviPorodice_<guid>.formArray[]` sa `ImePrezimeClanaPorodice_…`, `JMBG_…`, `ZakaziTerminZa_…{Naziv, Sifra}`; podnosilac: `UkljuciPodnosioca_…` (checkbox „Zakazujem termin za sebe“), `ZakaziTerminZa_…{Naziv, Sifra}`, `PolicijskaStanica_…{Naziv, Sifra}`. Ključevi nose GUID iz konfiguracije usluge, pa ih aplikacija čita iz `configuration`, ne zakucava.
  - Spisak stanica: `smoValue` je JSON niz od 99 parova `{Key, Value}`.
  - Rezervacija za više osoba: `POST zakazivanje/api/Appointments` sa `customerIDs[]`, `numberOfCustomers`, `servicePointId`, `locationId`, `addressId`, `appointmentDate`, `appointmentTime`, `serviceRequestId`.
  - Podnošenje: „Podnesi zahtev“ šalje `POST api/ServicesRequest/<id>/send-request` (telo `{}`, odgovor `{details: []}`), stranica javlja „Vaš zahtev je uspešno podnet.“ i nudi anketu („Potrebno nam je Vaše mišljenje“, preskočiti).
  - Moji termini: `GET zakazivanje/api/Appointments/myappointments?pageNumber=…&pageSize=…` (stavke: datum, vreme, lokacija, šalter, `isCancelled`, `isConfirmed`, `isForMainUser`). Otkazivanje: potvrda „Da li ste sigurni…“, pa `DELETE zakazivanje/api/Appointments/<id>` (204) za svaku osobu.
  - Moje aktivnosti na euprava.gov.rs: dugmad „Preuzimanje zahteva“, „Promena termina“ (`zakazivanje/obrada-zahteva/promeni/<guid>`), „Otkazivanje termina“ (`zakazivanje/mojitermini/<guid>`).
  - Odustajanje od nacrta: „Odustani“, pa „Da“.
  - Nije snimljeno i nije potrebno: „Promena policijske stanice“ na kalendaru (stanica se bira u koraku 2).
- Ako eUprava promeni stranicu, aplikacija javlja da je usluga privremeno nedostupna. Popraviti skriptu.
- Lozinka se ne čuva. Korisničko ime se pamti kao kod ePoreza.
- Paket (odluka korisnika 11.12.2026): **besplatno** je rok važenja na ekranu kartice, dugme „Zakaži termin“, zakazivanje za sebe i za članove porodice (do 4, sa sačuvanim podacima), spisak šta se nosi i uplatnica za takse sa IPS QR kodom (ako iznosi i računi mogu pouzdano da se dobiju); **Lični** su podsetnici sa radnjom (klik vodi na zakazivanje) i „Moji termini“ sa podsetnikom dan pre.

### TODO: ePorezi i eUprava, prikaz u aplikaciji (zadatak korisnika 08.12.2026)

Panel sa eID prijavom (ConsentID) postoji od v2.52.0 (Portals.swift). Ostaje prikaz stanja poreza i staža u aplikaciji umesto stranice portala. Čeka prvu pravu prijavu, a ona čeka aktivaciju ConsentID-a: sve ConsentID stavke su zajedno u PROVERE.md, B2. Ako korisnik ne aktivira ConsentID, za ePorezi ostaje prijava ličnom kartom preko SmartBox zamene (PIN), a eUprava prima i korisničko ime sa lozinkom.

### TODO: nadzor skrivenih stranica (odluka korisnika 11.12.2026)

Kada državna stranica koju aplikacija koristi skrivena (kazne, provere, ePorezi, eUprava, zakazivanje i sve buduće) promeni izgled, vlasniku stiže mejl na vreme.

- **Izveštaj iz aplikacije:** kada skrivena stranica ne odgovori kako treba (nema polja, nepoznat odgovor, istek vremena), aplikacija sama šalje izveštaj na Worker, a Worker mejl na TO. Sadržaj: usluga, korak, adresa stranice, HTTP status, koje polje ili odgovor nedostaje, nazivi i id polja koje stranica sada ima, verzija aplikacije i sistema. **Bez ličnih podataka** (ime, JMBG, broj dokumenta, vrednosti polja se nikad ne šalju). Najviše jedan mejl po usluzi i verziji dnevno.
- **Dnevna provera bez korisnika:** Worker sa Cron Trigger-om (besplatno) jednom dnevno otvori javne stranice i proveri da li i dalje imaju očekivana polja, skripte i adrese API-ja. Kod promene šalje mejl sa razlikom. Stranice iza prijave (eZakazivanje, eUprava posle prijave) ovako ne mogu da se provere, za njih važi samo izveštaj iz aplikacije. Sajtovi iza Cloudflare zaštite mogu da odbiju Worker; to se vidi na prvoj proveri.
- Svaka skrivena usluga dobija opis očekivanog (polja, odgovori) na jednom mestu, da i aplikacija i Worker proveravaju isto.
- Deploy Worker-a pokreće korisnik (`npx wrangler@4 deploy` iz worker/).

### Podsetnici pre isteka: urađeno u v2.43.0

`CardReminders` (Checks.swift, UserDefaults `cardReminders`): lična karta 60 i 14 dana, zdravstvena 30 i 7 dana pre isteka kartice; id obaveštenja `id-expiry-…` / `card-expiry-…` + broj dana (šema lične karte iz v2.41.0 zadržana, `adopt` ih uvodi u spisak). Registracije vozila ostaju u `RegistrationReminders`, uz nazive (`registrationUntilLabels`) od v2.43.0. `SavedReminders` na dnu ekrana „Provere“ prikazuje sve i uklanja ih.

### TODO: snimiti saobraćajnu kao virtuelnu karticu

- [ ] **Saobraćajna dozvola:** kada je korisnik ubaci, odmah `eIsprava --dump`, pa `--virtual-compare --virtual-card=Saobraćajna` (podsetiti korisnika; odluka 08.12.2026). Zatim na virtuelnoj saobraćajnoj proveriti polisu (UOS) i parking.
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

### Može da se napravi, ali ne može da se testira bez korisnika (TODO, 02.12.2026)

- **ePorezi bez SmartBox-a: urađeno u v2.20.0, prijava potvrđena na pravom ePorezi 04.12.2026 (Brave).** Potpis prave poreske prijave još nije proveren: proverava se prvi put kada korisnik bude imao pravu prijavu za podnošenje (probni obrazac se ne potpisuje jer se potpisan podnosi). Lokalni WebSocket server (127.0.0.1:17165/20806/65097, samo poreklo eporezi.purs.gov.rs i test.purs.gov.rs), XML-DSig potpis (C14N, RSA-SHA256, enveloped) kvalifikovanim sertifikatom. Provereno: protokol bez PIN-a, potpis XML-a test ključem nezavisno potvrđen (signxml), izmena dokumenta se otkriva. Prava prijava na ePorezi sa PIN-om: samo kad je brojač 3. Safari možda blokira ws:// sa https stranice; tada Chrome ili Brave.
- **APR bez NexU-a: preskočeno (03.12.2026).** APR ima zvaničan NexU-APR za macOS (2.06, dmg na aplikacije3.apr.gov.rs/ElektronskoPotpisivanje). APR razgovara sa njim preko HTTPS-a na localhost:9889 (`/rest/apr/status`, `/rest/apr/sign`, XAdES-BASELINE-B, dokument preuzima i šalje sam NexU). Zamena bi tražila upis sopstvenog root sertifikata u Keychain i XAdES potpis, a ne može da se proveri bez pravog APR postupka.
- **CROSO:** potpis ide preko njihove aplikacije Security Tray (lokalni servis na localhost:9877, uputstvo „Problemi sa aplikacijom“ na croso.gov.rs). Na Mac-u radi samo prijava preko eID.gov.rs. Zamena kao kod SmartBox-a traži snimak saobraćaja sa Windows računara na kom Security Tray radi, uz korisnika koji ima pravu CROSO prijavu.
- **PKS kartice:** čitanje sertifikata (ATR „SCE 8.0-C1V0“ je isti kao kod jedne vrste zdravstvene knjižice, pa se razlikuju po aplikacijama na kartici). Treba PKS kartica za test.
- **Kvalifikovani vremenski žig (Pošta):** sada se koristi besplatan DigiCert/FreeTSA žig (nije kvalifikovan u Srbiji). Kvalifikovani žig Pošte se plaća; opcija za Poslovni paket.

### Preskočeno (ne može da se uradi)

- **Izabrani lekar i overa knjižice:** nisu zapisani na kartici. Od v2.41.0 se proveravaju na rfzo.rs preko dijaloga samog sajta (ekran „Provere“), bez ključa u aplikaciji.

- **Oružni list:** urađeno u v2.46.0 do v2.51.0 (čitanje, provera potpisa MUP-a, alati za vlasnika, obrasci, evidencija oružja). Otvoreno samo ono za šta treba nova kartica ili propis: [TODO-ORUZNI-LIST.md](TODO-ORUZNI-LIST.md).
- **Saobraćajna dozvola:** urađeno u v2.3.0 (BER format iz Baš Čelika). Proveriti na pravoj saobraćajnoj sa `--probe` čim bude dostupna.
- **Overa zdravstvene knjižice sa RFZO-a:** urađeno u v2.41.0 (ekran „Provere“).
- **Potpis više dokumenata, Word/ODT/RTF/TXT/HTML u PDF pa potpis, vidljiv pečat potpisa:** urađeno u v2.15.0.
- **Ugovori iz šablona (vozilo, stvari, zakup stana, zajam, punomoćje) i prijava gosta za eTurista:** urađeno u v2.15.0. Sopstveni Word šabloni firme (oznake `{{ime}}`, `{{jmbg}}`…): urađeno u v2.27.0, jedna osoba po dokumentu; više kartica u jednom šablonu kasnije, po potrebi. Firma kao ugovorna strana: urađeno u v2.21.0.
- **Elektronsko potpisivanje PDF-a:** urađeno u v2.12.0 (PAdES, potpis preko APDU komandi aplikacije, bez keychain-a). Proveriti na pravoj kartici: nova kartica (SCE 8.0) ima jedan sertifikat; da li ima nonRepudiation vidi se u `--probe`.
- **Provera potpisanog PDF-a:** urađeno u v2.11.0. Dodati korene Halcom, E-Smart i PKS kada se nađu na zvaničnim sajtovima sa objavljenim otiscima.
- **ePorezi.** Portal traži aplikaciju Smartbox. Baš Čelik ume da je emulira (`internal/smartbox`).
- **Čitanje sertifikata:** urađeno u v2.10.0 (rok važenja i brojač PIN-a na ekranu lične karte, podsetnik pre isteka).

## Istraživanje tržišta (04.12.2026)

Izvori: prijave korisnika za Baš Čelik i srb-id-pkcs11 na GitHub-u, App Store (ConsentID 1,7/5), Adobe forum, uputstva eUprave i Poreske uprave.

- Najčešće žalbe: instalacija na Mac-u za ljude koji nisu programeri (nepotpisan program, kompajliranje), kartice koje se ne čitaju (nove lične karte, stranci, knjižice, nove saobraćajne), različit MUP softver za kartice pre i posle 18.08.2014, ePorezi na Mac-u (do decembra 2024. samo Windows; SmartBox sada postoji i za macOS), PIN za ePoreze prolazi kroz stranicu, ConsentID nepraktičan za firme, Acrobat na Mac-u ne vidi sertifikat.
- Urađeno posle istraživanja (v2.24.0): „Upiši u formu“ (⌃⌥V, Poslovni), unos PIN-a za ePoreze u prozoru aplikacije kada je polje na stranici prazno, prednosti u README-u.
- Otvoreno:
  - **CROSO potpisivanje:** Security Tray (localhost:9877). Može samo uz korisnika koji ima CROSO postupak i Windows računar (snimiti protokol pa ga zameniti, kao SmartBox).
  - **Provera na pravim karticama:** lična karta za strance, nova saobraćajna, starije knjižice (`--probe`).
  - **Lokalni API za web sisteme firmi** (hotelski programi, rent-a-car): HTTP na 127.0.0.1 sa listom dozvoljenih sajtova. Tek kada neka firma zatraži integraciju; do tada „Upiši u formu“ pokriva potrebu.
  - **Sertifikati sa saobraćajne i knjižice:** potvrda da podaci nisu menjani (potpis izdavaoca). Treba prava saobraćajna za test.
  - **macOS 13 (Ventura): urađeno u v2.25.0** (Compat.swift). Nije provereno na Mac-u sa Ventura sistemom.
  - **Windows verzija:** većina žalbi na državni softver dolazi sa Windows-a. Strateška odluka, nije planirano.

## Fakture i paušal (istraživanje 06. i 07.12.2026; prvi deo urađen u v2.33.0)

**Šta aplikacija već sada radi:** prijava na eFakturu (SEF) ličnom kartom u svakom pregledaču i kvalifikovan potpis PDF-a sa vremenskim žigom. Fakturu ne pravi. SEF API ne traži potpis fakture: firma generiše API ključ u SEF-u (Podešavanja > API upravljanje) i program šalje UBL 2.1 XML. Postoji DEMO okruženje za test.

**Obaveze (izvori su komercijalni blogovi, pre izrade potvrditi sa knjigovođom i u Sl. glasniku 44/2021, 109/2025, 80/2026):**
- PDV obveznici: B2B i B2G samo preko SEF-a. Od 1.4.2026. PDV evidencija i interne fakture u SEF-u, rok 10 dana po isteku perioda (izvori se razilaze: 10. ili 12. u mesecu). Od 2027. prethodno popunjena PDV prijava iz podataka SEF-a.
- Paušalci van PDV-a: SEF nije obavezan, osim kada fakturišu javnom sektoru. Posle registracije sve fakture drugim korisnicima SEF-a idu kroz SEF, i to za tekuću i sledeću godinu. Fakture fizičkim licima, firmama van SEF-a i strancima ostaju PDF/email.
- Faktura paušalca: bez PDV-a, uz napomenu da obveznik nije u sistemu PDV-a (član 33 Zakona o PDV-u). KPO knjiga je jedina obavezna evidencija; svaka faktura se upisuje po datumu prometa, devize po srednjem kursu NBS. Granice: 6 miliona (paušal) i 8 miliona dinara u 365 dana (PDV).
- eOtpremnice: faza 1 od 1.1.2026. (javni sektor, akcize), faza 2 za privatni sektor od 1.10.2027. Od 1.7.2027. evidencija otkupa od poljoprivrednika van PDV-a.
- Kazne: pravno lice 200.000 do 2.000.000, preduzetnik 50.000 do 500.000 dinara, po prekršaju.

**Na šta se korisnici najviše žale:**
- Ulazna faktura koja se ne prihvati ili odbije u roku od 15 dana smatra se odbijenom, a PDV obveznik gubi odbitak prethodnog poreza za taj period. SEF često ne radi baš pred rok.
- SEF odbija fakturu zbog sitnica: pogrešan PIB, datum prometa posle datuma izdavanja, zbir koji se ne slaže sa stavkama, broj ugovora ili nabavke za javni sektor, duplikat. Tip obveznika izabran pri registraciji ne može da se promeni.
- Pravila se menjaju sa kratkim rokom (2024: manje od dve nedelje), dokumentacija oskudna, eID portal povremeno ne radi (poslednji put 03.12.2026).
- Velike firme traže eFakturu i od paušalaca koji nisu obavezni.
- Na Mac-u nema domaćeg programa: SEFLINK je iPad aplikacija (samo pregled i prihvatanje), ostali su web ili Windows.

**Konkurencija:** Paušalko 800 do 1.800 din mesečno (fakture, SEF, KPO, upozorenje za 6 i 8 miliona, QR nalozi za porez, kurs NBS; kasa +500). Fakturko (SEF inbox, podsetnici za neplaćene fakture). Kancelarko (Paragraf), Wings, Minimax za veće firme. Paket Poslovni (5.990 godišnje) je jeftiniji od jednog kvartala Paušalka.

**Prednost koju niko nema:** kupac fizičko lice se ne prepisuje, faktura se puni sa lične karte; vozilo sa saobraćajne. Postojeći tokovi dobijaju fakturu na kraju: radni nalog auto servisa, rent-a-car, članarina iz evidencije članova, komisiona prodaja. Faktura može da se pošalje i kao PDF sa kvalifikovanim potpisom i vremenskim žigom.

### Paušalko (konkurent, istraženo 07.12.2026)

Dve različite firme sa istim imenom:
- **pausalko.rs** (Paušalko DOO, Paraćin): web aplikacija za srpske paušalce, 1.000+ korisnika po njihovim rečima, Google 5,0 (64 ocene). Basic 1.000 din mesečno (800 uz godišnju), Standard 1.800 (1.440 uz godišnju), fiskalna kasa +500. Proba 15 dana. Prijava korisničkim imenom i lozinkom, podaci na njihovim serverima. Nema aplikaciju za Mac, iPhone ni Android, samo pregledač.
- **pausalko.com** (Modul42, Zagreb): hrvatski program, 5 ili 15 EUR mesečno. Nije konkurent na srpskom tržištu, ali ima funkcije koje srpski Paušalko nema (radni nalozi, otpremnice, narudžbenice, magacin, ponavljajući računi, evidencija aktivnosti po klijentu, članarine sa podsetnikom). Uzeto kao ideje.

Šta pausalko.rs **nema** (po njihovim stranicama): prijem i prihvatanje ulaznih eFaktura, ponavljajuće fakture, opomene klijentima, uvoz bankovnog izvoda, izbor jezika fakture, aplikacija za telefon ili računar, prijava ličnom kartom.

Prednosti eIsprava u odnosu na oba: podaci ostaju na Mac-u (bez tuđeg servera, lakše po ZZPL-u), kupac i vozilo se ne prepisuju (lična karta, saobraćajna), kvalifikovani potpis PDF-a, prijava na SEF, eUpravu i ePoreze (rešenje o paušalu) bez SmartBox-a, radni nalog, ugovori i evidencija članova već postoje.

### TODO: fakture i paušal (odluka korisnika 07.12.2026: praviti sve što je nađeno)

**Urađeno u v2.33.0 i v2.34.0:** novi paket **Paušal** i nova sekcija „Paušal“ u bočnoj traci, sa ekranima Pregled, Fakture, Kupci, Magacin, Sati rada, KPO knjiga, Porezi, eFaktura, Alati i Firma. Podaci su u `pausal.json` u folderu aplikacije (ulazi u rezervnu kopiju), SEF API ključ u Keychain-u. Sekcije bočne trake se skupljaju i otvaraju (harmonika).

**Šifre delatnosti (v2.35.0):** ceo spisak KD 2025 (651 grupa, 22 sektora) iz fajlova Republičkog zavoda za statistiku, sa tabelom prelaza iz KD 2010. Na ekranu Firma izbor sa spiska i upozorenje kada je upisana stara šifra; na ekranu Alati pretraga po šifri ili reči. Kada RZS objavi izmenu, podaci se ponovo generišu iz njihovih xlsx fajlova.

**Prvi koraci (v2.34.0):** na ekranu Pregled lista koraka koja se štiklira sama iz podataka: podaci firme, šifra delatnosti, poresko rešenje, prvi kupac, prva izdata faktura; opciono logo i eFaktura. Faktura ne može da se izda dok podaci firme (naziv, adresa, PIB, matični broj, tekući račun) nisu ispravni.

**Nedostaci u odnosu na konkurenciju (odluka korisnika 07.12.2026: praviti uz Windows i Android verziju):**
- [ ] Rad na više uređaja: Mac, Windows, Android (i iPhone), sa istim podacima.
- [ ] Sinhronizacija podataka između uređaja, šifrovana, bez čitanja podataka na serveru (end-to-end), uz izbor da podaci ostanu samo lokalno.
- [ ] Rezervna kopija van uređaja (sada samo fajl sa lozinkom koji korisnik sam čuva).
- [ ] Pristup knjigovođe bez slanja fajlova (deljeni pregled samo za čitanje).
- [ ] Istorija podrške i iskustvo korisnika: eFaktura proverena na pravim nalozima pre nego što se Paušal reklamira kao zamena za Paušalko.

**Nije provereno sa pravim podacima (uraditi pre prodaje paketa):**
- [ ] Slanje u SEF DEMO okruženje: faktura, avansni račun (386), knjižno odobrenje (381), otkazivanje, storno, ulazne fakture.
  - Urađeno bez SEF naloga (10.12.2026, v2.43.6): self-test piše probne dokumente u `$TMPDIR/eisprava-selftest-samples/` (faktura, avans, konačna faktura sa avansom i popustom na stavci, knjižno odobrenje). Svi prolaze zvaničnu OASIS UBL 2.1 šemu (`xmllint --schema`) i proveru EN 16931 pravila (`python3 Tests/ubl-rules.py $TMPDIR/eisprava-selftest-samples/ubl-*.xml`): zbirovi BR-CO-10/13/15/16, rok plaćanja BR-CO-25, razlog popusta BR-42, račun primaoca BR-61, bez praznih elemenata. Popravljeno: prazna adresa kupca više ne daje prazne elemente, knjižno odobrenje ima `PaymentDueDate`, popust na stavci ima šifru razloga 95. Zvanični EN 16931 Schematron (ConnectingEurope, Saxon) nije pokrenut: auto mode ne dozvoljava izvršavanje preuzetog jar-a; korisnik može da ga pokrene sam. Srpska pravila SEF-a (šifra SS, PDV-RS-33, JBKJS, datum prometa) proverava samo SEF; to i dalje čeka demo nalog.
- [ ] Sa knjigovođom: obavezni elementi fakture, datum knjiženja u KPO (sada datum prometa; avans na dan uplate, konačna faktura bez avansa), kurs NBS na dan prometa, stope poreza i doprinosa u kalkulatoru (10%, 24%, 10,3%, 0,75%), da li prihod iz inostranstva ulazi u 8 miliona.
- [ ] Uplatnice za porez: QR kod skenirati u aplikaciji banke (validator NBS: nbs.rs/QRcode/api/qr/v1/validate).
  - NBS validator, 10.12.2026 (v2.43.6): QR sa fakture, konačne fakture sa avansom, sve četiri poreske uplatnice (šifra 253, model 97) i nalog sa dugim tekstom prolaze („OK.“). Validator odbija ćirilicu u poljima N, P i S (greška 608) i tekst koji se završava razmakom (602); aplikacija sada prevodi ćirilicu u latinicu i skida razmak. Proveriti ponovo: `python3 Tests/ips-qr-validate.py $TMPDIR/eisprava-selftest-samples/ips-qr.txt` (tekstovi razdvojeni sa `---`, POST na validate). Ostaje: skeniranje u aplikaciji banke.
- [ ] Kurs se preuzima sa kurs.resenje.org (kopija NBS liste, bez ključa). Proveriti uslove NBS servisa za direktan izvor.

**A. Fakture**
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

**B. eFaktura (SEF)**
- [x] Vodič „Kako se otvara eFaktura“ na ekranu eFaktura, sa upozorenjem da se tip korisnika ne može promeniti (v2.34.0).
- [x] Slanje fakture u SEF (UBL 2.1, API ključ, demo okruženje kao opcija); broj iz SEF-a i status se vraćaju u aplikaciju. Pre slanja provera da li je kupac na eFakturi.
- [x] Provera pre slanja: PIB i matični broj kupca, datumi, stavke, strani i fizički kupci, broj ugovora.
- [x] Praćenje statusa svakih 30 minuta, sa obaveštenjem kada kupac prihvati ili odbije.
- [x] Otkazivanje (pre prihvatanja) i storno (posle prihvatanja) iz same fakture.
- [x] **Ulazne fakture:** provera svakih 30 minuta, obaveštenje za svaku novu i 3 dana pre isteka roka od 15 dana; prihvatanje, odbijanje sa razlogom i PDF iz aplikacije.
- [x] Izdata faktura sama ide u KPO i u limite.
- [ ] eOtpremnice za privatni sektor (obaveza od 1.10.2027 po više izvora). Istraženo 07.12.2026: poseban portal eotpremnica.efaktura.gov.rs sa sopstvenim API-jem i demo okruženjem; dokument je UBL 2.1 DespatchAdvice, uz potvrdu prijema (ReceiptAdvice) i odgovor (ApplicationResponse); uloge pošiljalac, primalac i prevoznik. Tiče se samo onih koji šalju robu drugim firmama, paušalci koji prodaju usluge je ne koriste. Praviti posle provere eFakture na SEF demo okruženju, oko sredine 2027, po važećem tehničkom uputstvu sa portala.
- [ ] Za PDV obveznike, kasnije: pojedinačna i zbirna PDV evidencija, interne fakture, evidencija otkupa od poljoprivrednika (od 1.7.2027).

**C. KPO i limiti**
- [x] KPO knjiga se vodi sama iz izdatih faktura, uz ručni unos; devize po kursu sa dokumenta.
- [x] Izvoz KPO u PDF i Excel (CSV).
- [x] Limiti 6 miliona (kalendarska godina) i 8 miliona (365 dana) sa trakama, grafikom po mesecima i preporukom iznad 80%.
- [x] Obaveštenje na Mac-u na 80%, 90% i 100% limita, jednom po pragu (v2.34.0).

**D. Porezi i doprinosi paušalca**
- [x] Uplatnice sa IPS QR kodom (šifra 253) za svaki mesec iz podataka sa rešenja, u PDF-u, sa oznakom „plaćeno“.
- [x] Unos iznosa, računa i poziva na broj sa rešenja.
- [x] Arhiva rešenja i dokumenata firme (v2.34.0).
- [x] Uputstvo kako se rešenje preuzima sa ePoreza (v2.37.0, dugme na ekranu Porezi).
- [x] Podsetnik 7 dana pred rok i na dan roka (15. u mesecu), sopstveni rokovi (komunalna taksa i drugo) sa podsetnikom.
- [x] Nalog za plaćanje sa QR kodom i spiskom šifara plaćanja.
- [x] Sačuvani primaoci za naloge i PDF naloga (v2.34.0).

**E. Besplatni alati**
- [x] Test samostalnosti (9 kriterijuma); kriterijum 6 se popunjava iz faktura.
- [x] Kalkulator poreza i doprinosa sa stopama koje se menjaju.
- [x] Spisak šifara plaćanja sa pretragom (zvanična NBS lista).
- [ ] Isti alati na sajtu, kao mamac za kupce (sajt se gradi uskoro, odluka 07.12.2026).

**F. Pregled i arhiva**
- [x] Pregled: prihod po mesecima, neplaćene fakture, rokovi u narednih 30 dana, ulazne eFakture koje čekaju.
- [x] Elektronska arhiva (ekran Arhiva): rešenja, APR izvodi, ugovori, izvodi, sopstveni dokumenti; pretraga, kategorije, rok čuvanja kao predlog (v2.34.0). Rokove po zakonu potvrditi sa knjigovođom.
- [x] Preporuke iz pravila, bez slanja podataka napolje (blizina limita, kupac preko 70% prihoda, faktura koja kasni, rešenje koje nije upisano).
- [ ] Analiza preko jezičkog modela, samo uz izričit pristanak. Odlučiti kasnije.

**G. Više firmi i knjigovođa**
- [x] Više firmi u jednoj aplikaciji, svaka sa svojim dokumentima, kupcima, brojevima i KPO knjigom.
- [x] Paket za knjigovođu: folder sa KPO (PDF i CSV), spiskom dokumenata i PDF-om svakog izdatog dokumenta za godinu.
- [x] Paket za knjigovođu po godini, kvartalu ili mesecu, sa ulaznim eFakturama, prilozima i dokumentima iz arhive (v2.34.0).
- [x] Više tekućih računa, jedan izabran za fakturu i QR kod.

**H. Iz hrvatskog Paušalka (pausalko.com)**
- [x] Otpremnica iz fakture; ponuda koja postaje faktura.
- [x] Narudžbenica dobavljaču, prijemnica iz narudžbenice.
- [x] Magacin: prijemnica, normativi, stanje i vrednost zalihe, upozorenje ispod minimuma, skidanje sa stanja pri fakturisanju.
- [x] Ugovori sa kupcima i podsetnik 30 i 7 dana pred istek.
- [x] Sati rada po klijentu, faktura iz neplaćenih sati, izveštaj u CSV.
- [x] Članarine: mejl člana i podsetnik mejlom preko programa Mail (v2.34.0). Automatsko slanje bez klika traži server (vidi „uz dodatni uslov“).

### TODO: uz dodatni uslov (odobrenje države, server ili posebna odluka)

Svaka stavka čeka uslov naveden uz nju. Uz svaku je navedeno šta u ROADMAP-u već postoji slično, da se rade zajedno.

- [ ] **Fiskalna kasa (ESIR):** račun izdaje samo softver koji je Poreska uprava odobrila rešenjem; virtuelni PFR važi samo za prodaju isključivo preko interneta, za prodavnicu treba LPFR uređaj. Dva puta: odobrenje sopstvenog ESIR-a ili saradnja sa odobrenim ESIR-om preko API-ja. *Slično:* „Fiskalni račun za svaku prodaju građanima“ u „TODO za prodaju“ (prodaja licenci eIsprava). Isti ESIR partner rešava oba.
- [ ] **Automatski fiskalni račun za web prodavnice** (WooCommerce, Shopify): traži uvek uključen server (Worker), ne Mac. *Slično:* „Lokalni API za web sisteme firmi“ (Istraživanje tržišta) i Worker licenci. Uslov: ESIR iz prethodne stavke.
- [ ] **Praćenje otvaranja mejla sa fakturom:** traži server koji beleži otvaranje i odluku o privatnosti (piksel u mejlu). *Slično:* slanje mejlova preko servera Queen of Compass („TODO za prodaju“).
- [ ] **Link za klijenta** (pregled sati rada i faktura u pregledaču, bez naloga): traži server. *Slično:* stranica „Moja licenca“ na Worker-u, isti obrazac (link sa tajnim ključem).
- [ ] **Uvoz bankovnog izvoda** i povezivanje uplata sa fakturama: traži primere izvoda svake banke (formati se razlikuju). Uslov: izvodi od korisnika.
- [ ] **eFaktura za kupce licenci** (firme): automatski iz Worker-a preko SEF API-ja. *Slično:* „eFaktura (SEF) automatski za firme“ u „TODO za prodaju“; `SEFClient` i `UBL` iz aplikacije su osnova. Uslov: API ključ SEF naloga QoC i server.
- [ ] **Program preporuka:** mesec dana besplatno za svakog preporučenog kupca (Worker licenci). Uslov: početak prodaje.
- [ ] **Vodič „Otvori paušalnu agenciju“** (APR, podaci sa lične karte, potpis karticom). Usluga registracije samo uz knjigovođu partnera.
- **Ne pravi se:** virtuelna kancelarija (adresa sedišta) i knjigovodstvene usluge. To su usluge koje traže prostoriju, prijem pošte, licenciranog knjigovođu i odgovornost za tuđe knjige; program ih ne može zameniti.

**Otvorena pitanja za korisnika**
- [x] Cene paketa (odluka korisnika 07.12.2026, v2.36.0): Besplatno (čitanje, prikaz, štampa, PDF, kopiranje), Lični 1.990, Paušal 5.990 (Lični i Paušal), Poslovni 5.990 (Lični i alati za firme, bez Paušala), Sve 8.990 (Lični, Paušal i Poslovni). Popust za više računara važi za Poslovni i Sve. Worker treba deploy-ovati da bi novi paket „sve“ mogao da se izda.
- [ ] Razgovor sa knjigovođom (vidi „Nije provereno sa pravim podacima“).

## Druge upotrebe čitača i kartice

- Prijava na državne portale preko eID.gov.rs: eUprava, eFaktura (SEF), APR, CROSO, eZUP i drugi portali koji koriste prijavu kvalifikovanim sertifikatom.
- Potvrda identiteta pri elektronskoj zameni vozačke dozvole na eUpravi.
- Firme koje uzimaju podatke sa lične karte: rent-a-car, hoteli i smeštaj (prijava gostiju), auto škole, agencije za registraciju vozila, osiguranja, notari, banke. Lista očitanih i CSV izvoz su napravljeni za njih.
- Apoteke, ordinacije i laboratorije: čitanje zdravstvene knjižice umesto prepisivanja LBO broja.
- Isti čitač radi i sa karticama drugih izdavalaca sertifikata (Pošta, PKS, Halcom, E-Smart). Za njih je potreban softver tog izdavaoca. Podrška za njih je moguća kasnije, posle provere njihovih modula za macOS.
