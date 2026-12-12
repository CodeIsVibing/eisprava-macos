# Provere i razgovori pre prodaje (07.12.2026)

Spisak onoga što aplikacija ne može da proveri sama: probe sa pravim nalozima, pitanja za knjigovođu i pitanja za Raiffeisen banku. Kada nešto završite, štiklirajte i upišite rezultat ispod stavke.

## Redosled rada (od 09.12.2026)

Idemo odozgo nadole. Posle svakog koraka štikliramo ga ovde i upisujemo rezultat kod same provere niže u fajlu. „Ti“ znači korisnik, „ja“ znači Claude.

**Već urađeno (Claude sam, 09.12.2026)**
- [x] 4.3 Moja licenca, pogrešan ključ: poruka „Ključ ne postoji. Proverite da li je prepisan tačno.“
- [x] 4.7 Kurs NBS: izvor koji aplikacija koristi daje isti kurs kao zvanična lista NBS, na 4 decimale.
- [x] 4.2 Sadržaj QR kodova proveren NBS validatorom. Pronađena i ispravljena greška za model 97 (v2.43.1, instalirana na ovom Mac-u).

**Faza A: bez PIN-a, može odmah**
- [x] A0. Objava v2.43.1 kupcima: objavljeno 09.12.2026 (GitHub release v2.43.1).
- [x] A1. Obaveštenja (4.8): probno obaveštenje stiglo 09.12.2026.
- [x] A2. Probni ključ Sve (4.4): ključ aktiviran, Fakture i Obrasci rade (09.12.2026).
- [x] A3. Moja licenca sa pravim ključem (4.3): server za probni ključ vraća paket Sve, važi do 9. januara 2027, Mac MacBook Air M1 sa eIspravom 2.43.3. Proverio Claude 09.12.2026.
- [ ] A4. Poresko rešenje (4.9): ti upišeš podatke sa rešenja. Mora pre A5, jer su bez rešenja uplatnice prazne.
- [ ] A5. QR u aplikaciji banke (4.2): ti skeniraš porez, doprinose i fakturu, bez potvrde plaćanja.
- [x] A6. Kurs u aplikaciji (4.7, koraci 1, 2 i 4): korisnik javlja da radi (09.12.2026). Usput nađena greška: „Još › Potpiši ličnom kartom“ izdavala je praznu fakturu bez pitanja; ispravljeno u v2.43.5.
- [ ] A7. Mejl sa prilogom (4.6): ti pošalješ fakturu iz eIsprave, ja proveravam u Gmail-u da su stigla oba PDF-a.
- [ ] A8. Saobraćajna i zdravstvena (4.10): ti ubacuješ kartice i upisuješ šta nedostaje.
- [ ] A9. Kazne i registri (4.11, 4.12): ti prepisuješ slike, ja pratim rezultat i greške.
- [ ] A10. Knjigovođa i banka (2, 3): ja pišem mejlove sa pitanjima, ti ih šalješ. Odgovore upisujemo ispod pitanja.

**Faza B: posle MUP-a, tek kada eIsprava pokaže 3 pokušaja PIN-a**
- [ ] B1. Prijava u tri pregledača i na četiri portala (4.1).
- [ ] B2. ConsentID, sve stavke zajedno (premešteno 12.12.2026: A11 ne može pre aktivacije ConsentID-a).
  - [ ] B2.1 Registracija na eid.gov.rs karticom i aktivacija ConsentID-a na telefonu. Android aplikacija: https://play.google.com/store/apps/details?id=nl.aeteurope.mpki.gui (link sa eid.gov.rs). QR kod ili parametre za aktivaciju daje eID nalog posle prijave karticom (PIN samo kada je brojač 3) ili šalter za registraciju.
  - [ ] B2.2 (bivši A11) Prijava na ePorezi i eUpravu preko panela (v2.52.0): lična karta u čitaču, „Provere“, pa „Stanje poreza (ePorezi)“. Ti potvrdiš prijavu u aplikaciji ConsentID na telefonu, ja proveravam da se otvori poreska kartica i da isti panel posle otvori „Staž i matični podaci (eUprava)“ bez nove prijave. Ako prijava ne prođe zato što ConsentID nije podešen, panel treba da vodi na postojeći vodič „Potpis u oblaku“ (generisanje parametara na eid.gov.rs); taj link se dodaje samo ako se pokaže da fali.
  - [ ] B2.3 Prikaz stanja poreza i staža u aplikaciji: tokom B2.2 aplikacija se pokreće sa `EIS_PORTAL_LOG=1` i beleži samo strukturu stranica (putanje, nazivi kolona, duži nizovi cifara zamenjeni sa `#`). Iz toga ja pravim prikaz poreza i staža u aplikaciji umesto stranice portala.
- [ ] B3. Potpis PDF-a i provera u Adobe Reader-u (4.5).
- [ ] B4. eFaktura na demo okruženju (1).

## 1. eFaktura (SEF) na demo okruženju

Demo okruženje je odvojeno od pravog. Fakture u njemu nemaju pravno dejstvo, pa se tu sme probati sve, i greške.

**Pre početka:** firmu na SEF-u registruje njen zakonski zastupnik ili osoba koju je on ovlastio. Za QoC to je Irena, ako se proba radi na QoC. Prijavljujete se svojom ličnom kartom, pa proba ide na firmu u kojoj ste vi zastupnik ili ovlašćeno lice.

- [ ] **Prijava.** Otvorite https://demoefaktura.mfin.gov.rs u Brave-u i izaberite prijavu preko eID portala. eIsprava radi kao čitač, PIN kartice upisujete samo kada je brojač PIN-a na 3.
- [ ] **Registracija firme na demo okruženju.** Prvi put sistem traži registraciju i tip korisnika. Ako je firma već registrovana na pravom SEF-u, a na novom demo okruženju još nema nalog, registracija se prenosi sama. Obrnuto ne važi: demo registracija ne prelazi na pravi SEF.
- [ ] **API ključ.** Na demo portalu: Podešavanja, pa API upravljanje, pa generisanje ključa. Uključite API status. Ključ važi samo na okruženju na kom je napravljen.
- [ ] **U eIspravi:** Paušal, eFaktura. Nalepite ključ, uključite „Demo okruženje“, kliknite proveru veze.
- [ ] **Firma u eIspravi** (Paušal, Firma): PIB, matični broj i tekući račun moraju biti isti kao kod firme registrovane na SEF-u.
- [ ] **Kupac.** Na ekranu Kupci upišite firmu koja je na eFakturi i kliknite proveru registracije. Bez kupca koji je na SEF-u faktura ne može da se pošalje.
- [ ] **Redosled probe** (posle svakog koraka pogledajte i demo portal, deo Izlazne fakture):
  1. Faktura: izdati, pa „Pošalji u eFakturu“. Status u eIspravi i na portalu treba da bude isti.
  2. Otkazivanje te fakture pre nego što je kupac prihvati.
  3. Nova faktura, koju kupac prihvati na demo portalu, pa storno.
  4. Avansni račun (386), pa konačna faktura sa odbijenim avansom.
  5. Knjižno odobrenje (381) na jednu fakturu.
  6. Ulazna faktura: neko vam pošalje fakturu na demo okruženju. eIsprava treba da javi obaveštenje u roku od 30 minuta. Prihvatite jednu, a drugu odbijte sa razlogom.
- [ ] **Za svaku grešku:** snimak ekrana poruke iz eIsprave i sa portala, i broj fakture.

Korisni linkovi:
- Demo portal: https://demoefaktura.mfin.gov.rs
- Pravi portal: https://efaktura.mfin.gov.rs
- Uputstva i API dokumentacija: https://www.efaktura.gov.rs (deo za dokumentaciju; Swagger je dostupan i iz dela API upravljanje na portalu)
- Koraci za API ključ (PDF Ministarstva finansija): https://www.efaktura.gov.rs/extfile/sr/236/eFaktura_Koraci_API_.pdf

## 2. Razgovor sa knjigovođom

**Faktura i KPO**
- [ ] Obavezni elementi fakture paušalca i tačan tekst napomene da obveznik nije u sistemu PDV-a (član 33 Zakona o PDV-u).
- [ ] Faktura fizičkom licu: dovoljni su ime i adresa, bez JMBG-a?
- [ ] Datum upisa u KPO: datum prometa ili datum uplate? Kako se upisuje avans, a kako konačna faktura posle avansa?
- [ ] Kurs NBS za fakturu u evrima: na dan prometa ili na dan izdavanja?
- [ ] Da li prihod iz inostranstva ulazi u limit od 8 miliona (PDV) i u limit od 6 miliona (paušal)?
- [ ] Stope za 2027: porez 10%, PIO 24%, zdravstvo 10,3%, nezaposlenost 0,75%. Da li važe i koje su osnovice?
- [ ] Koliko dugo se čuvaju: fakture, KPO, poresko rešenje, izvodi, ugovori. Aplikacija sada predlaže 10 godina, a za APR dokumente trajno.
- [ ] U kom obliku želi paket za knjigovođu: PDF i CSV po mesecu, kvartalu ili godini. Da li mu treba još nešto?

**eFaktura za QoC**
- [ ] Da li QoC treba da se registruje na SEF i koji tip korisnika da izabere. Izbor kasnije ne može da se promeni.

**Šifra delatnosti i paušal QoC**
- [ ] QoC ima 74.10, koja se od 1.1.2027 deli na 74.11, 74.12, 74.13 i 74.14. APR bira novu šifru sam. Koja odgovara poslu QoC i da li to menja iznos paušala?
- [ ] Prodaja licenci eIsprava je delatnost 58.29 (izdavanje ostalog softvera). Da li se upisuje u APR i šta se dešava sa paušalom ako prodaja programa postane glavni prihod?
- [ ] Da li prihod od licenci i dalje drži QoC ispod 6 miliona? Šta se radi kada se limit približi?

**Prodaja licenci**
- [ ] Kupac fizičko lice plaća karticom ili uplatom na račun: da li je potreban fiskalni račun i preko kog ESIR-a?
- [ ] Kupac firma: račun preko eFakture ili PDF. Kupac iz inostranstva: šta se izdaje?
- [ ] Ugovor između autora programa (Bojan) i QoC: licenca ili prenos prava, podela prihoda. Kako se oporezuje deo koji ide autoru?
- [ ] Popust za više računara i godišnja pretplata: kako se knjiže?

## 3. Raiffeisen banka (račun QoC)

**Internet prodaja licenci**
- [ ] Da li QoC kao paušalac može da dobije prihvatanje platnih kartica na internetu (e-commerce)? Koji su uslovi, dokumenti i provizija?
- [ ] Šta banka traži na sajtu pre odobrenja: uslovi korišćenja, politika privatnosti, pravila o povraćaju novca, kontakt, cene u dinarima?
- [ ] Kako se tehnički povezuje: stranica banke za plaćanje i automatska potvrda uplate na naš server. Postoji li test okruženje?
- [ ] Da li nude IPS plaćanje za internet prodaju (QR kod ili „Pokaži“) sa automatskom potvrdom?
- [ ] Kada novac stiže na račun i koliko košta mesečno, a koliko po transakciji?

**Uplate na račun i izvodi**
- [ ] U kom formatu se može preuzeti izvod iz e-banking-a (XML, CSV, PDF)? Zatražite primer izvoda bez stvarnih podataka. Treba za uvoz izvoda i povezivanje uplata sa fakturama.
- [ ] Postoji li API za stanje i promene na računu za pravna lica?

**Devize**
- [ ] Devizni račun QoC za uplate kupaca iz inostranstva: uslovi i provizija za priliv.

## 4. Šta treba da probate lično (sem faktura)

Poređano po važnosti. Kod svake probe sa PIN-om prvo pogledajte u eIspravi broj preostalih pokušaja PIN-a (ekran sa podacima kartice). PIN upisujte samo kada piše 3. Ako piše manje, stanite i javite mi.

**Ako prijava javi „Greška“:** izvadite karticu iz čitača i ubacite je ponovo, pa zatvorite pregledač sa ⌘Q i otvorite ga. Od verzije 2.37.2 drajver posle ažuriranja sam ponovo učita karticu, pa ovo treba retko.

### 4.1 Prijava na portale (eID, eUprava, eFaktura, ePorezi)
- [x] Chrome: prijava na eid.gov.rs sa PIN-om prošla 07.12.2026.
- [x] Safari: prijava prošla 07.12.2026, bez PIN-a jer je kartica ostala otključana posle Chrome-a. Ponoviti sa tek ubačenom karticom, da se vidi prozor za PIN.
- [ ] 1. Ubacite karticu. Sačekajte da eIsprava prikaže podatke i broj pokušaja PIN-a (treba da piše 3).
- [ ] 2. Ako se na vrhu ekrana pojavi narandžasta poruka da prijava u pregledaču ne radi, izvadite karticu i ubacite je ponovo.
- [ ] 3. Zatvorite pregledač do kraja (⌘Q), pa ga otvorite. Pregledač čita listu sertifikata samo pri pokretanju.
- [ ] 4. Otvorite https://eid.gov.rs, izaberite „Kvalifikovani elektronski sertifikat“, pa „Prijavite se“.
- [ ] 5. Pregledač nudi sertifikat sa vašim imenom. Izaberite ga i potvrdite.
- [ ] 6. macOS traži PIN kartice. Upišite ga jednom, pažljivo.
- [ ] 7. Upišite rezultat: radi ili ne radi, i tačan tekst greške ako je ima.
- [ ] 8. Ponovite korake 3 do 7 u sva tri pregledača: Safari, Chrome, Brave. Upišite rezultat za svaki.
- [ ] 9. Ista prijava na https://euprava.gov.rs, https://demoefaktura.mfin.gov.rs i https://eporezi.purs.gov.rs (za ePorezi u eIspravi prvo otvorite „Prijava na portale“).
- [ ] 10. Posle probe pogledajte broj pokušaja PIN-a. Treba opet da piše 3.

### 4.2 QR kod u aplikaciji banke

**Rezultat 09.12.2026 (Claude):** QR nizovi iz aplikacije poslati NBS validatoru (nbs.rs/QRcode), sa izmišljenim podacima. Faktura (šifra 221, model 00) i avans: ispravni. Porez (šifra 253, model 97): NBS je odbijao poziv na broj sa crticama i poziv sa pogrešnim kontrolnim brojem. Ispravljeno u v2.43.1: za model 97 QR nosi samo cifre, a za pogrešan kontrolni broj aplikacija ne pravi QR i piše zašto. Ostaje skeniranje u aplikaciji banke.
- [ ] 1. U eIspravi otvorite Paušal, pa Porezi. Kod tekućeg meseca kliknite „Uplatnice“.
- [ ] 2. Na telefonu otvorite aplikaciju banke i izaberite plaćanje skeniranjem QR koda (IPS skeniraj).
- [ ] 3. Skenirajte QR kod sa ekrana, za porez.
- [ ] 4. Proverite pre potvrde: primalac, račun primaoca, iznos, šifra plaćanja 253, model 97 i poziv na broj kao na rešenju.
- [ ] 5. Ne potvrđujte plaćanje. Izađite iz naloga.
- [ ] 6. Isto za doprinose (svaki QR kod na strani).
- [ ] 7. Otvorite jednu fakturu (Paušal, Fakture), kliknite PDF i skenirajte QR kod sa fakture. Treba da se vide račun vaše firme, iznos i broj fakture u pozivu na broj.
- [ ] 8. Ako aplikacija banke javi grešku, upišite njen tekst i za koji QR kod.

### 4.3 Stranica „Moja licenca“

**Rezultat 09.12.2026 (Claude):** stranica radi. Pogrešan, prazan i skraćen ključ vraćaju „Ključ ne postoji. Proverite da li je prepisan tačno.“, i za pregled i za oslobađanje Mac-a. Korak 3 (09.12.2026): za probni ključ ET25S-… stranica dobija paket Sve, važi do 9. januara 2027, Mac MacBook Air · Apple M1, macOS 26.5.2, eIsprava 2.43.3. Email je prazan jer je ključ izdat bez adrese kupca.
- [ ] 1. Otvorite https://citac-licne-karte-kontakt.akl-okidac.workers.dev/licenca
- [ ] 2. Upišite postojeći licencni ključ.
- [x] 3. Proverite: tačan paket, datum isteka i Mac na kom je ključ aktivan.
- [x] 4. Upišite pogrešan ključ: stranica treba da kaže da ključ ne postoji.

### 4.4 Probni ključ za paket Sve

**Rezultat 09.12.2026 (Claude):** probni ključ izdat (porudžbina PROBA-4.4, važi do 9.1.2027). Mejl stigao: naslov „eIsprava · Vaši licencni ključevi“, oznaka PAKET SVE, cena 8.990 din, ključ i dugme „Šta sadrži paket Sve“. Nalazi:
- Spisak šta paket sadrži nije u samom mejlu, postoji samo dugme.
- Dugme vodi na queenofcompass.com/eisprava/#paket-sve, a ta stranica vraća 404. Stranica sa opisom paketa još nije napravljena (ROADMAP, „Stranica sa opisom paketa“).
- U tekstualnoj verziji mejla stoji „9. 12. 2026..“, sa dve tačke.
- Pošiljalac je eisprava@dynamiczenpath.com, a prodavac Queen of Compass. Odlučiti da li tako ostaje.
- [x] 1. Javite mi da izdam probni ključ za paket Sve sa slanjem mejla na vašu adresu.
- [x] 2. Proverite mejl: naslov, paket Sve, cena 8.990, spisak šta sadrži, dugme „Šta sadrži paket Sve“.
- [x] 3. U eIspravi otvorite Licenca, „Unesi licencni ključ“, nalepite ključ.
- [x] 4. Bočna traka treba da kaže „Paket Sve“. Otvorite jedan ekran iz Paušala (Fakture) i jedan iz Poslovnog (Obrasci). Oba treba da rade.
- [ ] 5. Posle probe mi javite, pa vraćam vaš pravi ključ ili oslobađam probni.

### 4.5 Potpis PDF-a i provera u Adobe Reader-u
- [ ] 1. Ako nemate Adobe Acrobat Reader, preuzmite ga sa https://get.adobe.com/reader/
- [ ] 2. Proverite da je broj pokušaja PIN-a 3.
- [ ] 3. U eIspravi otvorite „Potpiši dokument“ i izaberite bilo koji PDF (npr. fakturu iz eIsprave).
- [ ] 4. Potpišite, upišite PIN, sačuvajte potpisan fajl.
- [ ] 5. Otvorite potpisan fajl u Adobe Reader-u. Kliknite panel „Potpisi“ (Signatures) gore desno.
- [ ] 6. Upišite šta piše: ime potpisnika, da li je potpis važeći, da li je dokument menjan posle potpisa, vremenski žig.
- [ ] 7. Ako piše da identitet potpisnika nije poznat, to je očekivano dok Adobe ne zna srpski koreni sertifikat. Upišite tačan tekst.
- [ ] 8. Isti fajl otvorite u eIspravi, „Proveri potpis“. Treba da piše da je potpis ispravan.
- [ ] 9. Broj pokušaja PIN-a posle probe: treba 3.

### 4.6 Mejl sa fakturom i prilogom
- [ ] 1. Paušal, Fakture, otvorite jednu fakturu.
- [ ] 2. U delu Prilozi dodajte bilo koji PDF.
- [ ] 3. Kliknite „Pošalji mejlom“. Otvara se program Mail sa novom porukom.
- [ ] 4. Za primaoca upišite svoju adresu i pošaljite.
- [ ] 5. Proverite u prijemu: PDF fakture i prilog, oba se otvaraju.

### 4.7 Kurs NBS

**Rezultat 09.12.2026 (Claude):** izvor kursa koji aplikacija koristi (kurs.resenje.org) daje isto što i zvanična lista NBS, na 4 decimale. EUR 09.12.2026: 117,6460. EUR 14.11.2026 (subota, važi lista od petka): 117,6203. USD 09.12.2026: 108,1902. Ekran fakture nije otvaran; to je korak A6.
- [ ] 1. Paušal, Fakture, nova faktura, valuta EUR.
- [ ] 2. Sačekajte da se kurs popuni sam.
- [x] 3. Na https://nbs.rs otvorite kursnu listu za isti dan i uporedite srednji kurs za EUR.
- [ ] 4. Promenite datum prometa na neki dan iz prošlog meseca i kliknite dugme „Srednji kurs NBS“ pored kursa. Uporedite sa kursnom listom NBS za taj dan.
- [ ] 5. Nacrt fakture obrišite.

### 4.8 Obaveštenja na Mac-u

**Rezultat 09.12.2026:** probno obaveštenje (privremeni build, nije objavljen) stiglo je i vidi se. Dozvola uključena za Desktop, Notification Center i Lock Screen, zvuk uključen. Stil je „Temporary“ (nestaje posle nekoliko sekundi). Preporuka je „Persistent“, da se podsetnik o isteku kartice i ulazna faktura ne propuste.
- [x] 1. Otvorite Podešavanja sistema, Obaveštenja, pa eIsprava.
- [x] 2. Uključite „Allow notifications“ (Dozvoli obaveštenja). Za Alert Style izaberite „Persistent“ (na starijem macOS-u „Alerts“, odnosno „Upozorenja“). Takvo obaveštenje ostaje dok ga ne zatvorite.
- [x] 3. Javite mi, pa ću pokrenuti probno obaveštenje da vidite kako izgleda.

### 4.9 Poresko rešenje
- [ ] 1. Paušal, Porezi, dugme „Kako se preuzima rešenje“. Pratite korake sa pravim rešenjem.
- [ ] 2. Preuzeto rešenje prevucite u Paušal, Arhiva.
- [ ] 3. Na ekranu Porezi upišite iznose, račune i pozive na broj sa rešenja.
- [ ] 4. Otvorite uplatnicu za tekući mesec i uporedite je sa uplatnicom koju sada koristite: svako polje treba da bude isto.

### 4.10 Saobraćajna dozvola i zdravstvena knjižica
- [ ] 1. Ubacite saobraćajnu dozvolu. Proverite: registarska oznaka, marka, model, vlasnik, datum važenja.
- [ ] 2. Ubacite zdravstvenu knjižicu. Proverite: ime, LBO, broj zdravstvenog osiguranja, osiguranje do.
- [ ] 3. Ako neko polje nedostaje ili je pogrešno, uslikajte ekran (podatke prekrijte pre slanja).

### 4.11 Provera kazni
- [ ] 1. Ubacite svoju ličnu kartu i otvorite „Provera kazni“ (grupa „Moja lična karta“). Proverite: vidi se kartica sa imenom i JMBG-om sa samo poslednje 4 cifre. Sajt registra se ne vidi.
- [ ] 2. Označite „Ovo je moja lična karta“. Za nekoliko sekundi treba da se pojavi slika sa dva broja i polje „Zbir“.
- [ ] 3. Upišite zbir i pritisnite Enter. Treba da se pojavi zelena kartica „Nemate neplaćenih kazni“ ili crvena sa brojem kazni i spiskom predmeta.
- [ ] 4. Kliknite dugme za novu sliku pored slike. Slika treba da se promeni.
- [ ] 5. Upišite namerno pogrešan zbir. Treba da ostane pitanje sa novom slikom i porukom da zbir nije tačan.
- [ ] 6. Kliknite „Proveri ponovo“. Treba da se pojavi nova slika.
- [ ] 7. Izvadite karticu. Provera treba odmah da se zatvori.
- [ ] 8. Ako postoji kazna: proverite sud, broj predmeta i datum, pa kliknite „Uplatnice na sajtu registra“.
### 4.12 Provere u javnim registrima
- [ ] 1. Lična karta u čitaču, otvorite „Provere“. Označite „Ovo je moja kartica“ i kliknite „Proveri“ kod biračkog spiska. Prepišite tekst sa slike i pritisnite Enter. Zapišite šta aplikacija pokaže i uporedite sa sajtom upit.birackispisak.gov.rs.
- [ ] 2. Upišite namerno pogrešan tekst: treba da ostane pitanje sa novom slikom i porukom.
- [ ] 3. „Podseti me“ kod isteka lične karte: pojavi se zvonce, a u System Settings › Notifications je eIsprava uključena.
- [ ] 4. Zdravstvena knjižica: „Proveri“ kod overe i kod izabranog lekara. Bez slike, odgovor stiže sam. Uporedite datum overe sa rfzo.rs.
- [ ] 5. Saobraćajna dozvola: polisa (prepisati sliku) i dnevne parking karte (bez slike). Uporedite sa sajtovima UOS i Parking servisa.
- [ ] 6. Ekran ugovora: otvorite šablon, sakrijte eIsprava iza drugog programa i ubacite karticu. Kartica treba da se upiše bez pomeranja miša. Probajte i dugme „Učitaj karticu ponovo“.

