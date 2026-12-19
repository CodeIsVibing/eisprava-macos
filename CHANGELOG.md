# Changelog

## v2.52.2 (2026-12-19)

- **„Ukloni aplikaciju“ više ne briše evidencije.** Do sada je uklanjanje trajno brisalo celu fasciklu sa podacima (članove, vozila, paušal sa fakturama i KPO knjigom, evidenciju oružja i dnevnik obrade), bez Kante, iako je prozor za potvrdu pominjao samo podešavanja i listu očitanih. Sada se briše samo lista očitanih (tuđi lični podaci); evidencije i dnevnik ostaju u `~/Library/Application Support/eIsprava`, a prozor za potvrdu to kaže. Evidenciju oružja Zakon o oružju i municiji traži da se čuva trajno.

## v2.52.1 (2026-12-19)

- **Ispravan tekst u PDF-u.** Sistemski font crta slovo Đ istim oblikom kao Ð, a ćirilično „к“ istim oblikom kao „ĸ“. Zato su pretraga, kopiranje i čitač ekrana u PDF-u dobijali pogrešno slovo, iako je odštampano izgledalo ispravno (npr. „Марĸо“ umesto „Марко“). Izveštaj kartice, fakture, uplatnice, nalog za plaćanje, KPO knjiga, knjiga oružja i vidljivi potpis sada koriste font Helvetica Neue, koji ova slova beleži tačno. Font je malo zbijeniji, pa duge kartice ponekad staju na stranu manje. Self-test proverava da tekst iz PDF-a zadržava Đ i к.

## v2.52.0 (2026-12-12)

- **ePorezi i eUprava u aplikaciji.** Na ekranu „Provere“, uz ličnu kartu, „Stanje poreza (ePorezi)“ i „Staž i matični podaci (eUprava)“ otvaraju portal u panelu aplikacije umesto u pregledaču. Prijava ide preko eID.gov.rs (ConsentID); jedna prijava važi za oba portala dok je aplikacija otvorena, a ništa ne ostaje na Mac-u posle zatvaranja.
- **Rokovi za oružni list na ekranu „Provere“.** Kada je u čitaču oružni list, ekran „Provere“ prikazuje njegove rokove (istek oružnog lista, lekarsko uverenje, dozvole), isto kao ekran kartice.
- **Sačuvani podsetnici obuhvataju oružje.** Spisak „Sačuvani podsetnici“ sada prikazuje i rokove za oružni list i uklanja ih zajedno sa zakazanim obaveštenjima.

## v2.51.1 (2026-12-12)

- **PDF i štampa više ne odsecaju podatke.** Izveštaj je uvek imao tačno jednu stranu, pa se sve što nije stalo gubilo: kod oružnog lista sa više komada oružja PDF se završavao na prvom oružju, a duža zdravstvena knjižica gubila je kraj. Sada se izveštaj prelama na onoliko strana koliko treba, bez deljenja jedne grupe podataka, sa brojem strane u dnu.
- **Dugački nazivi polja se prelamaju** umesto da se odseku (npr. „Dokument, vlasnik i fotografija“ u proveri MUP potpisa).
- **Ispravno prevođenje Љ, Њ i Џ u obrascima.** Imena i adrese u obrascima za oružje sada se pišu kao LJ, NJ i DŽ (DZ) umesto L, N i D.
- **Provera pre svakog izdanja:** PDF svake demo kartice i anonimne kopije oružnog lista mora da sadrži svako polje. Nova komanda `--pdf-check <snimak>` proverava isto na sačuvanim karticama i ispisuje samo brojeve i nazive polja, bez vrednosti.

## v2.51.0 (2026-12-12)

- **Podsetnik za istek oružnog lista.** Oružni list sa rokom važenja dobija sopstveni podsetnik: datum se upisuje sam sa kartice, a macOS podseća 90 i 30 dana pre isteka i na dan isteka.
- **Izvoz u Excel čuva svako oružje.** Lista očitanih dokumenata ranije je u Excel upisivala samo prvo oružje sa oružnog lista. Sada svako oružje ima svoje kolone („Oružje 2: Marka“, „Oružje 2: Fabrički broj“…).
- **Oružni list u tekstovima aplikacije.** Poruka za nepoznatu karticu, prozor „O aplikaciji“, potvrda vraćanja rezervne kopije (sada pominje i evidenciju oružja) i README navode oružni list.

## v2.50.1 (2026-12-12)

- **Izjava o obradi podataka obuhvata oružni list i evidenciju oružja.** Izjava u Podešavanja › Podaci sada navodi da se čita i oružni list, i da evidencija oružja čuva JMBG, broj isprave i prebivalište, jer to traži Zakon o oružju i municiji, trajno i šifrovano.
- **Alati za oružni list provereni na kopiji prave kartice.** Interna provera pre svakog izdanja pravi izjavu o nestanku i prijemnicu za servis od anonimne kopije pravog oružnog lista sa šest komada oružja. Provera kartice u čitaču (`--probe`) ispisuje i rezultat alata za oružni list, samo kao brojeve, bez podataka sa kartice.

## v2.50.0 (2026-12-12)

- **Evidencija oružja za prodavnice, servisere, strelišta i klubove** (Za firme › Evidencija oružja). Vodi podatke koje traži Zakon o oružju i municiji: nabavku, prodaju oružja i municije, komisionu prodaju, popravke i prepravke, korisnike strelišta, poslugu, prijem na čuvanje i članove kluba. Lice se upisuje sa lične karte, a oružje i isprava sa oružnog lista, jednim klikom.
- **Provere pre prodaje.** Aplikacija upozorava kada kalibar municije nije upisan na oružnom listu kupca, kada oružni list ne glasi na kupca, kada je za oružje za ličnu bezbednost potrebno odobrenje (najviše 100 komada) i dok oružni list nije proveren u MUP aplikaciji. Kod strelišta upozorava na korisnika mlađeg od 18 godina i na isteklu ličnu kartu.
- **Rokovi prema policiji.** Prodaje oružja i prepravke koje još nisu prijavljene policiji stoje na vrhu, sa brojem preostalih dana od 15, a macOS podseća 3 dana pre roka. Svakog 10. januara stiže podsetnik za izvod za prošlu godinu, koji se dostavlja do 31. januara. Članovima kluba se prati rok za dvogodišnji dokaz o sportskoj aktivnosti.
- **Izvoz:** izvod za MUP za prošlu godinu i svi upisi u Excel, i knjiga za štampu u PDF-u, jer se evidencija vodi i u pisanom obliku.
- **Zaštita podataka.** Zakon za ovu evidenciju traži JMBG, pa se ona čuva šifrovana i otvara se tek posle Touch ID-ja ili lozinke Mac-a. Rezervna kopija u Podešavanjima je obuhvata, zajedno sa rokovima vlasnika oružja.
- **Na ekranu oružnog lista** dugme „Upiši u evidenciju“ otvara novi upis sa podacima sa kartice.

## v2.49.0 (2026-12-12)

- **Šest novih obrazaca za oružje.** Svi uzimaju podatke sa kartica u čitaču:
  - **Izjava o nestanku oružja** za vlasnika: oružni list daje vlasnika i sve oružje, upisuje se samo kada, gde i kako. Nestanak se prijavljuje policiji najkasnije za 24 sata.
  - **Komisiona prodaja oružja** između vlasnika i prodavnice, sa proverom da oružni list glasi na vlasnika.
  - **Prijemnica oružja za servis** i **Potvrda o vraćenom delu oružja** za servisere. Potvrda navodi tačan datum do kog vlasnik predaje zamenjeni deo policiji (8 dana od popravke).
  - **Korisnik strelišta**: podaci koje strelište mora da vodi za svakog korisnika i izjava o bezbednom rukovanju. Aplikacija upozorava kada korisnik nema 18 godina ili mu je lična karta istekla. Kada se ubaci i oružni list korisnika, obrazac beleži da upoznavanje sa rukovanjem nije obavezno.
  - **Obaveštenje o takmičenju** za policiju, sa izračunatim rokom od 72 sata pre početka.
- **Na ekranu oružnog lista** su dugmad za izjavu o nestanku, komisionu prodaju i prijemnicu za servis.

## v2.48.0 (2026-12-12)

- **Rokovi za vlasnika oružja sa podsetnikom.** Na ekranu oružnog lista upisuje se jednom do kada važi lekarsko uverenje, a macOS podseća 75, 45 i 15 dana pre isteka, jer se novo uverenje predaje najkasnije 15 dana ranije. Za oružje za ličnu bezbednost isto važi za dozvolu za nošenje i odobrenje za municiju, a za sportsko oružje za dvogodišnji dokaz o aktivnosti do 31. januara. Za lekarsko uverenje aplikacija predlaže datum sa kartice.
- **Šta zakon traži za ovo oružje.** Napomene prema oružju sa kartice: kako se čuva oružje i municija (sef, kasa ili metalni orman od pet komada), koliko metaka sme za ličnu bezbednost, rok za višak municije 18.07.2027. i do kada važi oružni list. Aplikacija upozorava kada adresa na oružnom listu nije ista kao na ličnoj karti istog vlasnika, jer se oružni list posle selidbe nosi u policiju u roku od 15 dana.
- **Kalibri za municiju.** Svaki kalibar sa oružnog lista jednom, uz oružje kome pripada.
- **Vodiči korak po korak:** prodaja oružja, promena adrese, nestanak, nasleđe, čuvanje, posluga, lekarsko uverenje, servis i prepravka, i rokovi novog zakona 2027. Svaki korak navodi član zakona.
- **Kopiraj spisak oružja** kopira broj oružnog lista i svako oružje sa markom, kalibrom i fabričkim brojem, za prijavu nestanka, osiguranje ili lovačko udruženje.
- **Oružni list bez datuma važenja** prikazuje se kao „Oružni list bez roka važenja“, kako je u novom zakonu.

## v2.47.0 (2026-12-12)

- **Provera MUP potpisa na oružnom listu.** Aplikacija proverava sva tri potpisa sa kartice: podatke o dokumentu, vlasniku i fotografiji, adresu i spisak oružja. Za svaki deo piše da li ga je potpisao MUP i da li su podaci ostali nepromenjeni. Potpis službenika koji je upisao oružje važi i kada je njegov sertifikat u međuvremenu istekao, kao kod pasoša, i to piše uz potpis. Provera radi bez interneta i bez PIN-a.
- **Demo oružni list.** `--demo` sada ima i izmišljen oružni list sa dva komada oružja, a `--demo-weapon` ga odmah prikazuje.
- **Vrsta oružja je čitljiva.** Umesto šifre kao `PUS-LOV-KAR-KUG` aplikacija piše „Puška lovačka karabin kuglara“, a šifra ostaje u posebnom polju „Šifra vrste“.
- **„Upiši u formu“ i Word šabloni za oružni list.** Vlasnik oružnog lista se upisuje kao osoba kada lična karta nije pročitana, a svako oružje ima svoje oznake (`oruzje_1_marka`, `oruzje_2_kalibar`…).
- **Ugovor o kupoprodaji oružja.** Prodavac sa oružnog lista, kupac sa lične karte, oružje po izboru sa kartice, cena i broj odobrenja za nabavku. Ugovor napominje overu kod javnog beležnika i rok od osam dana za registraciju, i upozorava kada oružni list ne glasi na prodavca.
- **Štampa na ćirilici ostavlja šifre i marke latinicom.** Šifre, kalibri, fabrički brojevi i marke vozila i oružja više se ne preslovljavaju.
- **Datum na kraju spiska oružja** je preimenovan u „Rok sa spiska oružja“, jer je u budućnosti; najverovatnije je to rok lekarskog uverenja.

## v2.46.1 (2026-12-12)

- **Oružni list prikazuje datum poslednje izmene spiska oružja** u podacima o dokumentu, umesto kao nepoznato polje u grupi „Ostalo“.
- **Provera na anonimnoj kopiji pravog oružnog lista.** Interna provera pre svakog izdanja sada čita i anonimnu kopiju prave kartice sa šest komada oružja, bez ijednog stvarnog podatka.

## v2.46.0 (2026-12-12)

- **Oružni list se čita.** Kada se oružni list ubaci u čitač, aplikacija prikazuje podatke o dokumentu, vlasnika sa adresom i fotografijom, i svako upisano oružje posebno: vrstu, namenu, kategoriju, marku, model, kalibar (kod dvocevki oba), fabrički broj, broj cevi, evidencijski broj, ko je upisao oružje i kada. Do sada je aplikacija ovu karticu pokušavala da pročita kao saobraćajnu, jer imaju isti čip, i nije uspevala. Polja koja aplikacija još ne ume da imenuje prikazuju se kao „Polje“ sa brojem, da se nijedan podatak sa kartice ne izgubi.
- **Snimak kartice čita fajlove do kraja.** Neke kartice na zahtev za više bajtova nego što je ostalo u fajlu ne odgovaraju sa tačnim brojem, nego greškom. Snimak je tada prestajao da čita i gubio kraj fajla. Sada traži manje delove dok ne pročita i poslednji bajt. Snimak beleži i veličinu i uslove pristupa svakog fajla.
- **Poređenje prave i virtuelne kartice ide polje po polje.** Na oružnom listu se nazivi polja ponavljaju za svako oružje, pa je poređenje po nazivu javljalo razlike kojih nema.
- **Anonimni snimak ne briše slova Č, Ć, Š, Ž i Đ iz strukture.** Tekst sa ovim slovima je ranije bio zamenjen nulama, pa je anonimna kopija imala manje polja od prave kartice.

## v2.45.5 (2026-12-12)

- **Zahtev se podnosi i posle rezervacije termina.** Kada eUprava rezerviše termin, ona ponovo učita stranicu zahteva. Aplikacija je poslednji korak, podnošenje zahteva, počinjala na stranici koja se upravo zamenjivala, pa je ostajala na poruci „Podnosim zahtev…“ i na kraju javljala da zahtev nije podnet. Sada sačeka novu stranicu i tek onda podnosi zahtev.

## v2.45.4 (2026-12-12)

- **Zakazivanje bira termin i iz mreže termina na eUpravi.** Kada eUprava prikazuje slobodne termine kao mrežu po danima, ćelije nemaju ispisano vreme dok se preko njih ne pređe mišem. Aplikacija sada termin pronalazi po vremenu u ćeliji i bira kolonu izabranog dana.
- **Rezervacija se proverava pre slanja.** Pre nego što zahtev za rezervaciju ode eUpravi, aplikacija proverava da su dan i vreme u njemu baš oni koje ste izabrali. Ako se ne poklapaju, zahtev se ne šalje i ništa nije zakazano.
- **Termin koji se u međuvremenu popunio se ne zakazuje.** Pre izbora termina aplikacija proverava da je on i dalje slobodan na eUpravi.

## v2.45.3 (2026-12-12)

- **Zakazivanje prepoznaje i drugi izgled kalendara na eUpravi.** eUprava slobodne termine prikazuje ili kao spisak za izabrani dan, ili kao mrežu termina za više dana. Aplikacija sada prepoznaje oba. Termin iz mreže bira samo kada je na stranici jedini sa tim vremenom, da ne bi zakazala pogrešan dan.

## v2.45.2 (2026-12-12)

- **Zakazivanje prepoznaje termin i kada ga eUprava ispisuje drugačije.** Termin „10:30-10:45“ se pronalazi i kada stranica ima razmake ili drugu vrstu crte. Ako termin ipak nije pronađen, poruka to tako i kaže, umesto da javi da termin više nije slobodan.
- **Izbor datuma učitava nedelju jednom.** Kalendar za izbor datuma je slao dva ista zahteva eUpravi.

## v2.45.1 (2026-12-12)

- **Lična karta je odmah spremna za prijavu kada se ubaci.** Pri svakom pokretanju aplikacija je ponovo prijavljivala svoj drajver kartice sistemu, a sistem je na to gasio drajver koji radi. Kada se kartica ubaci dok je aplikacija zatvorena, aplikacija se sama otvori, pa se drajver gasio baš dok je čitao karticu. Prijava ličnom kartom na eUpravu, zakazivanje i potpis u pregledaču tada nisu videli sertifikat dok se kartica ne izvadi i vrati. Sada aplikacija prijavljuje drajver samo kada nije već prijavljen.

## v2.45.0 (2026-12-11)

- **Kalendar zakazivanja po nedeljama.** Slobodni termini se prikazuju za jednu radnu nedelju, uvek od ponedeljka do petka. Dugmad „Prethodna nedelja“ i „Sledeća nedelja“ menjaju nedelju, a klik na datum u sredini otvara kalendar u kome se bira bilo koji dan, pa se prikaže njegova nedelja. Dan bez slobodnog termina je posivljen i ne može da se izabere. Ranije je „Sledeći dani“ posle niza popunjenih dana vraćao na početak, pa se nije moglo dalje.
- **Pretraga policijskih stanica na oba pisma.** Stanica se nalazi bez obzira na to da li se kuca latinicom ili ćirilicom i da li se pišu kvačice: „cacak“, „Čačak“ i „Чачак“ daju isti rezultat.
- **Termin u drugom mesecu se zakazuje ispravno.** Pre rezervacije aplikacija pomera kalendar na eUpravi tačno na mesec izabranog termina.

## v2.44.8 (2026-12-11)

- **Brži ulaz u uslugu zakazivanja.** Kada se obrazac usluge sam ponovo prijavi, aplikacija odmah ponavlja prvi korak na novoj stranici, umesto da čeka minut i po. Probni prolaz na pravoj eUpravi sada prolazi ceo put: prijava ličnom kartom, spisak stanica, nacrt zahteva, slobodni termini i povlačenje nacrta.

## v2.44.7 (2026-12-11)

- **Prijava pri zakazivanju sačeka tek ubačenu karticu.** Kada se lična karta ubaci neposredno pre prijave, sistemu treba nekoliko sekundi da objavi sertifikat sa nje. Zakazivanje je tada odmah javljalo da sertifikat nije pronađen. Sada čeka do 15 sekundi.

## v2.44.6 (2026-12-11)

- **Zakazivanje ne staje na ulazu u uslugu.** Obrazac usluge se posle otvaranja sam još jednom prijavljuje i pri tome učita novu stranicu. Ako se to desilo dok je aplikacija čekala odgovor stare stranice, čekala je zauvek. Sada svaki korak ima rok od minut i po, posle kog se ponavlja na novoj stranici.

## v2.44.5 (2026-12-11)

- **Napušten nacrt zahteva se povlači i sa kalendara.** Kada korisnik pogleda slobodne termine i izađe bez zakazivanja, aplikacija povlači nacrt zahteva na eUpravi. Dugme „Odustani“ postoji samo na obrascu usluge, pa sa kalendara povlačenje nije radilo i nacrt je ostajao u „Moje aktivnosti“. Sada se aplikacija prvo vrati na obrazac.

## v2.44.4 (2026-12-11)

- **Prijava ličnom kartom pri zakazivanju se ne zaustavlja posle PIN-a.** Skrivena stranica eUprave se ne vidi na ekranu, pa ju je sistem uspavljivao posle nekoliko sekundi. Dok korisnik kuca PIN, prođe baš toliko, i prijava je stala bez greške. Sada stranica zakazivanja ostaje budna. Vreme za prijavu od 120 sekundi računa se tek od trenutka kada se zatraži PIN.

## v2.44.3 (2026-12-11)

- **Zakazivanje bira pravo dugme za prijavu ličnom kartom.** Na strani za prijavu postoje dva dugmeta „Prijavite se“, jedno za korisničko ime i lozinku i jedno za sertifikat. Zakazivanje je ponekad kliknulo prvo, pa se strana za prijavu samo ponovo učitala i PIN nije bio zatražen. Sada klikće samo dugme za prijavu sertifikatom.

## v2.44.2 (2026-12-11)

- **Zakazivanje pronalazi prijavu na eUpravi.** Link „Prijava“ na eUpravi nalazi se u padajućem meniju „Moja eUprava“, pa ga zakazivanje nije videlo i javljalo je da dugme za prijavu nije pronađeno. Sada prvo otvara taj meni.

## v2.44.1 (2026-12-11)

- **Probni prolaz zakazivanja vidi dugme za prijavu.** U režimu `--booking-dry-run` skrivena stranica eUprave bila je široka jednu tačku, pa je dobila izgled za telefon i dugme „Prijava“ se sakrilo u meni. Sada ima istu širinu kao u aplikaciji. Zakazivanje u samoj aplikaciji se ne menja.

## v2.44.0 (2026-12-11)

- **Zakazivanje termina za novu ličnu kartu i pasoš.** Nova stavka „Zakazivanje termina“ u delu „Moja lična karta“ zakazuje termin u policijskoj stanici preko eUprave, bez otvaranja ijedne stranice eUprave. Korisnik se prijavljuje ličnom kartom i PIN-om, bira za koga je termin (za sebe i do četiri člana porodice), da li mu treba lična karta, pasoš ili oba, bira stanicu i slobodan termin u kalendaru aplikacije. Aplikacija zatim rezerviše termin i podnosi zahtev, a eUprava šalje potvrdu na mejl. Podaci članova porodice čuvaju se samo na ovom Mac-u, za sledeće zakazivanje. Uz zakazivanje stoji spisak šta se nosi u stanicu.
- **Upozorenje o isteku lične karte na ekranu kartice.** Kada lična karta ističe za manje od šest meseci ili je već istekla, iznad podataka sa kartice stoji rok i dugme „Zakaži termin“.
- **Alat za pripremu zakazivanja više ne beleži ime naloga.** Ime prijavljenog korisnika u zaglavlju eUprave sada se maskira i u snimku toka.

## v2.43.9 (2026-12-11)

- **Alat za pripremu zakazivanja beleži i spiskove koje server šalje kao tekst.** eUprava spisak policijskih stanica i izgled obrasca šalje kao tekst unutar odgovora. Alat `--record-flow` sada i taj tekst rastavlja na delove, i dalje bez vrednosti. Običan rad aplikacije se ne menja.

## v2.43.8 (2026-12-11)

- **Alat za pripremu zakazivanja termina za ličnu kartu i pasoš.** Pre nego što aplikacija nauči da sama zakazuje termin kod MUP-a, treba videti kako usluga na eUpravi izgleda iznutra. Novi režim `--record-flow` otvara eUpravu u posebnom prozoru, gde se korisnik prijavljuje ličnom kartom i prolazi kroz zakazivanje. Aplikacija beleži samo raspored stranica: koja polja i dugmad postoje i kakav oblik imaju odgovori servera. Lične podatke ne beleži: imena, brojeve i ono što korisnik ukuca maskira, a snimak ostaje samo na ovom Mac-u. Običan rad aplikacije se ne menja.

## v2.43.7 (2026-12-11)

- **Paketi u tabeli cena su zeleni linkovi.** Na ekranu Licenca imena paketa (Lični, Paušal, Poslovni, Sve) više nemaju obojenu pozadinu. Tekst je zelen, a pod mišem se pojavi blaga pozadina, isto kao kod dugmeta za licencu u bočnoj traci. Klik i dalje otvara opis paketa na sajtu.

## v2.43.6 (2026-12-10)

- **QR kod za plaćanje radi i kada je ime firme napisano ćirilicom.** Validator Narodne banke odbija ćirilicu u imenu primaoca, platioca i u svrsi plaćanja, pa aplikacije banaka takav QR kod ne bi prihvatile. Aplikacija sada ova polja prevodi u latinicu i uklanja razmak sa kraja teksta. Svi QR kodovi sa faktura i poreskih uplatnica provereni su na validatoru NBS.
- **eFaktura: tri ispravke pre prvog slanja u SEF.** Kada kupac nema upisanu ulicu ili poštanski broj, faktura više ne sadrži prazna polja. Knjižno odobrenje sada ima rok plaćanja, a popust na stavci ima šifru razloga, kako traži evropski standard EN 16931. Faktura, avans, konačna faktura sa avansom i knjižno odobrenje prolaze zvaničnu UBL 2.1 šemu.

## v2.43.5 (2026-12-09)

- **Nedovršen dokument se više ne izdaje sam.** PDF, Štampaj, Pošalji mejlom i Potpiši ličnom kartom izdaju nacrt, a do sada su to radili bez ikakve provere i bez pitanja, pa je i prazna faktura mogla da postane izdata i zaključana. Sada ove akcije prvo proveravaju isto što i dugme „Izdaj“ (kupac, stavke sa opisom i cenom, kurs). Pre izdavanja aplikacija pita da li da izda dokument, jer posle toga ne može da se menja.
- **Brisanje praznog izdatog dokumenta.** Dokument koji je ovom greškom ostao izdat, a nema nijednu stavku sa opisom i iznos mu je nula, može da se obriše: Još, pa „Obriši prazan dokument“.

## v2.43.4 (2026-12-09)

- **Paketi u tabeli cena su dugmad.** Na ekranu Licenca ime svakog paketa (Lični, Paušal, Poslovni, Sve) je dugme u boji paketa, iste kao u mejlu sa ključem. Klik otvara opis tog paketa na sajtu. Stranica sa opisom paketa se još pravi.

## v2.43.3 (2026-12-09)

- **Licenca u bočnoj traci je jedno dugme.** Stanje licence i „Unesi licencu“ sada su jedno dugme u dva reda, sa zajedničkim isticanjem pod mišem. Dok ključ nije unet (proba i besplatna verzija), oba reda su zelena. Sa aktivnim paketom ostaje jedan red sa imenom paketa.
- **Cene na ekranu Licenca su pregledne.** Umesto jednog pasusa, na dnu ekrana je tabela: paket, cena i šta sadrži, svaki paket u svom redu. Ispod su posebno napisani cena po računaru i popusti.

## v2.43.2 (2026-12-09)

- **„Unesi licencu“ u bočnoj traci.** Dok traje proba ili nema paketa, ispod reda sa stanjem licence stoji i red „Unesi licencu“. Oba reda otvaraju Licencu. Kada je paket aktivan, ostaje samo red sa imenom paketa. Red sa stanjem („Proba: još 12 dana“) nije izgledao kao nešto na šta se klikće.

## v2.43.1 (2026-12-09)

- **QR kod za porez i doprinose prolazi u aplikaciji banke.** Kada je poziv na broj po modelu 97 upisan sa crticama (kao na rešenju), QR kod je nosio i crtice, a NBS takav kod odbija. Sada QR kod nosi samo cifre. Provereno NBS validatorom.
- **Provera poziva na broj po modelu 97.** Ako kontrolni broj poziva na broj nije tačan, aplikacija ne pravi QR kod koji bi banka odbila. Na uplatnici i u nalogu za plaćanje piše da poziv na broj treba ponovo prepisati sa rešenja.

## v2.43.0 (2026-12-08)

- **Podsetnik pre isteka za svaku karticu.** Pored lične karte (60 i 14 dana ranije) i zdravstvena knjižica ima podsetnik, 30 i 7 dana pre isteka kartice. Saobraćajna i dalje ima podsetnik za registraciju.
- **Sačuvani podsetnici.** Na dnu ekrana „Provere“ je spisak svih podsetnika (kartice i registracije vozila), i kada kartica nije u čitaču. Svaki se uklanja jednim klikom, zajedno sa zakazanim obaveštenjima.
- **Izabrani lekar: tačna poruka.** Provera izabranog lekara trenutno ne radi ni na sajtu RFZO: umesto podataka sajt vraća svoju početnu stranicu. Aplikacija je to prikazivala kao „lekar nije pronađen“. Sada piše da RFZO trenutno ne daje ovaj podatak i vodi na RFZO usluge na eUpravi.

## v2.42.0 (2026-12-08)

- **Virtuelna kartica za testiranje.** Snimak kartice (`--dump`) aplikacija sada može da koristi kao karticu u čitaču: `--virtual-card` uzima najnoviji snimak, `--virtual-card=Zdravstvena` najnoviji snimak te vrste, a `--virtual-card=<putanja>` tačno taj fajl. Radi i bez čitača. Snimci ostaju šifrovani na ovom Mac-u i nigde se ne šalju.
- `--virtual-compare --virtual-card=<vrsta>` čita pravu karticu i snimak i kaže da li daju iste podatke. Ispisuje samo nazive polja, nikad vrednosti.

## v2.41.0 (2026-12-08)

- **Nov ekran „Provere“.** Za karticu u čitaču aplikacija proverava javne državne registre i pokazuje odgovor na svom ekranu. Sajt se ne vidi, a podaci sa kartice se upisuju sami.
  - Lična karta: birački spisak (da li ste upisani i gde glasate), uz prečicu do provere kazni.
  - Zdravstvena knjižica: do kada je overena i ko je izabrani lekar, prema RFZO. Ove dve provere ne traže prepisivanje slike.
  - Saobraćajna dozvola: polisa autoodgovornosti prema Udruženju osiguravača Srbije i neplaćene dnevne parking karte Parking servisa Beograd.
- **Podsetnik pre isteka lične karte.** macOS podseća 60 i 14 dana pre isteka.
- Prečice do stanja poreza na ePorezima i do staža i matičnih podataka na eUpravi.
- **Kartica se učitava i dok je prozor iza drugih programa.** Dok je čitač priključen, macOS više ne usporava aplikaciju u pozadini. Ranije se kartica na ekranu ugovora pojavljivala tek kada se miš pomeri preko aplikacije. Na ekranu ugovora postoji i dugme „Učitaj karticu ponovo“.

## v2.40.0 (2026-12-08)

- **Provera kazni na jednom ekranu aplikacije.** Sajt registra se više ne prikazuje. Aplikacija ga otvara u pozadini, sama upiše ime, prezime i JMBG sa kartice i pokaže samo sliku sa dva broja. Korisnik označi „Ovo je moja lična karta“, upiše zbir i pritisne Enter. Odgovor stiže kao velika zelena ili crvena kartica, sa spiskom predmeta, sudom i datumom kada kazne postoje.
- PIN više nije potreban. Izbor pisma i dugme za štampu su uklonjeni. Uplatnice se otvaraju na sajtu registra jednim dugmetom.
- Pogrešan zbir ostaje na istom pitanju sa novom slikom i porukom. Nova slika se dobija dugmetom pored slike.

## v2.39.0 (2026-12-08)

- **Rezultat provere kazni piše aplikacija.** Posle pretrage iznad registra stoji jasan odgovor: da nema neplaćenih kazni, ili koliko stavki postoji i kod kog suda. Kada zbir sa slike nije tačan ili ima previše pretraga, i to piše. Dovoljno je upisati zbir sa slike i pritisnuti Enter.
- **Provera bez PIN-a.** Ko ne zna PIN, klikne „Ne znam PIN“ i potvrdi da je kartica njegova. Ime, prezime i JMBG se i tada upišu sami.

## v2.38.1 (2026-12-08)

- **Saobraćajni prekršaji na eUpravi.** Na ekranu „Provera kazni“ dugme vodi pravo na uslugu MUP-a „Pregled saobraćajnih prekršaja“: aktuelni i završeni prekršaji, iznos i rok za uplatu, kazneni poeni i zabrana upravljanja vozilom. Novo dugme vodi na „Izjašnjenje o upravljanju vozilom“, za poziv MUP-a da vlasnik vozila navede ko je vozio.
- Napomena o pravilu iz člana 173 Zakona o prekršajima: ko u roku od 8 dana plati polovinu kazne, postupak je završen.
- Uklonjen netačan red da kaznene poene MUP izdaje samo na zahtev, uz taksu. Poeni se sada vide besplatno u pregledu na eUpravi.

## v2.38.0 (2026-12-08)

- **Provera kazni.** Novi ekran u grupi „Moja lična karta“ otvara Registar neplaćenih kazni Ministarstva pravde u samoj aplikaciji. Posle PIN-a lične karte ime, prezime i JMBG se upišu sami, a vi samo upišete odgovor sa slike i kliknete Pretraga. Rezultat i uplatnice mogu da se odštampaju. Funkcija je besplatna.
- PIN se traži jer je pretraga za drugu osobu kažnjiva. Kada se kartica izvadi ili zameni, pretraga se odmah zatvara. Aplikacija ne čuva ništa od pretrage: ni kolačiće ni stranice.
- Na istom ekranu piše šta registar ne pokazuje i gde se to proverava: prekršaji na eUpravi, kazneni poeni kod MUP-a i kazne za parking kod gradskog parking servisa.

## v2.37.3 (2026-12-08)

- **Instalacija na novom Mac-u radi do kraja.** Instalaciona skripta se tiho prekidala posle koraka „2/3 Instaliram u Applications...“ kada eIsprava nije bila pokrenuta, a to je uvek slučaj pri prvoj instalaciji. Skripta je pokušavala da zatvori aplikaciju i shvatala kao grešku to što aplikacija ne radi. Sada nastavlja dalje. Aplikacija je ista kao u v2.37.2, promenjena je samo instalaciona skripta.

## v2.37.2 (2026-12-07)

- **Prijava ličnom kartom u pregledaču radi i posle ažuriranja.** Kada se aplikacija ažurira dok je kartica u čitaču, macOS ugasi drajver kartice. Kada ga posle toga ponovo pokrene, drajver nije umeo da ponovo učita karticu, pa Chrome, Brave i Safari nisu dobijali sertifikat dok se kartica ne izvadi i vrati. Drajver sada sam pronađe karticu u čitaču i nastavi da radi.
- Prva potvrđena prijava na eID ličnom kartom u Chrome-u preko drajvera eIsprave, sa PIN-om.

## v2.37.1 (2026-12-07)

- **Upozorenje kada prijava u pregledaču ne može da radi.** Kada se aplikacija ažurira dok je lična karta u čitaču, macOS ugasi drajver kartice i ponovo ga pokrene tek kada se kartica ubaci. Pregledač tada nema sertifikat i eID javlja grešku. eIsprava sada to primeti i na ekranu kartice napiše da karticu treba izvaditi i ubaciti ponovo.
- Spisak provera pre prodaje (PROVERE.md) sa uputstvom korak po korak za svaku probu.

## v2.37.0 (2026-12-07)

- **Uputstvo za poresko rešenje.** Na ekranu Porezi novo dugme „Kako se preuzima rešenje“ vodi kroz prijavu na ePorezi, poresko sanduče, čuvanje rešenja u arhivi i upis iznosa za uplatnice.
- **Ekran „Priključite čitač kartica“** sada izgleda kao ekran koji čeka karticu: ista boja i isto blago pulsiranje ikonice.

## v2.36.0 (2026-12-07)

- **Nova podela paketa.** Paušal i Poslovni su sada odvojeni paketi, a novi paket Sve sadrži oba. Lični je deo svakog paketa. Čitanje, prikaz, štampa, PDF i kopiranje ostaju besplatni, bez roka.
- **Cene godišnje:** Lični 1.990 din, Paušal 5.990 din, Poslovni 5.990 din (bez Paušala), Sve 8.990 din. Popust za 3, 5 i 10 računara važi za Poslovni i Sve.
- Na ekranu Licenca uz svaku funkciju piše u kojim paketima je dostupna, a zaključana funkcija kaže koji paket je otvara.

## v2.35.0 (2026-12-07)

- **Šifre delatnosti.** Ceo spisak nove klasifikacije KD 2025 (Sl. glasnik RS 91/2026, važi od 1.1.2027) sa 651 šifrom u 22 sektora, preuzet iz zvaničnih fajlova Republičkog zavoda za statistiku.
- Na ekranu Firma šifra se bira sa spiska, a ispod polja piše naziv delatnosti. Ako je upisana stara šifra iz KD 2010, aplikacija pokazuje u koje nove šifre prelazi i napominje da APR promenu radi sam.
- Na ekranu Alati nova kartica za pretragu šifri po broju ili reči. Pretraga po staroj šifri pokazuje i nove šifre u koje ona prelazi.

## v2.34.0 (2026-12-07)

- **Prvi koraci na ekranu Pregled.** Lista onoga što treba podesiti pre prve fakture: podaci firme, šifra delatnosti, iznosi sa poreskog rešenja, prvi kupac i prva izdata faktura, uz opcioni logo i eFakturu. Koraci se štikliraju sami čim su podaci ispravno upisani, a klik na korak otvara deo gde se podešava.
- **Faktura ne može da se izda bez ispravnih podataka firme** (naziv, adresa i mesto, PIB, matični broj, tekući račun), ni u stranoj valuti bez kursa. Aplikacija tačno kaže šta nedostaje.
- **Faktura iz obrazaca:** dugme „Napravi fakturu“ na radnom nalogu, rent-a-car ugovoru, najmu vozila, komisionoj prodaji, zakupu i kupoprodaji pravi nacrt fakture sa kupcem i iznosom iz obrasca. Zakup dobija mesečno ponavljanje.
- **Članarine:** mejl člana, podsetnik o članarini mejlom i faktura za članarinu, iz menija „Članarina“ u evidenciji članova.
- **Prilozi uz fakturu:** specifikacija, ugovor ili izveštaj idu u isti mejl i u paket za knjigovođu.
- **Arhiva:** nov ekran za poreska rešenja, APR izvode, ugovore, izvode i druge dokumente firme, sa kategorijom, datumom i rokom čuvanja. Dokumenti ulaze u rezervnu kopiju.
- **Paket za knjigovođu** po godini, kvartalu ili mesecu, sa ulaznim eFakturama, prilozima i dokumentima iz arhive.
- **Obaveštenje kada prihod pređe 80%, 90% i 100%** limita od 6 i 8 miliona.
- **Nalog za plaćanje:** sačuvani primaoci i PDF naloga sa QR kodom.
- **Vodič „Kako se otvara eFaktura“** na ekranu eFaktura, korak po korak.

## v2.33.1 (2026-12-07)

- **Sekcije bočne trake se sada stvarno otvaraju i zatvaraju klizanjem.** U 2.33.0 sadržaj sekcije se samo pojavljivao i nestajao, bez animacije. Stavke sada klize ispod naslova sekcije i postepeno se pojavljuju. Kada je uključeno „Smanji pokrete“ u macOS-u, stavke se samo postepeno pojavljuju i nestaju.

## v2.33.0 (2026-12-07)

- **Novi paket Paušal i nova sekcija „Paušal“ u bočnoj traci**, za preduzetnike paušalce. Sve ostaje na vašem Mac-u, bez naloga na tuđem serveru.
- **Fakture i ostali dokumenti:** faktura, predračun, avansni račun, knjižno odobrenje, ponuda, otpremnica, narudžbenica i prijemnica. PDF sa svim podacima firme i kupca, napomenom da PDV nije obračunat (član 33) i NBS IPS QR kodom za plaćanje. Brojevi rastu sami po godini, u formatu koji sami odredite. Kupac fizičko lice se upisuje sa lične karte, bez JMBG-a na fakturi. Valute sa srednjim kursom NBS jednim klikom, faktura na srpskom ili engleskom. Ponuda i predračun postaju faktura jednim klikom, avans se odbija u konačnoj fakturi, faktura dobija otpremnicu ili knjižno odobrenje.
- **Slanje i naplata:** PDF u novoj poruci u programu Mail, potpis ličnom kartom, uplate i delimične uplate, opomena za neplaćenu fakturu, ponavljajuće fakture (aplikacija na vreme pravi nacrt i javlja vam).
- **eFaktura (SEF):** slanje fakture preko API ključa, provera pre slanja svega zbog čega SEF najčešće odbija fakturu, praćenje statusa, otkazivanje i storno. Ulazne eFakture: obaveštenje za svaku novu i 3 dana pre isteka roka od 15 dana, prihvatanje i odbijanje iz aplikacije. Ključ se čuva u Keychain-u. Postoji i demo okruženje za probu.
- **KPO knjiga** se popunjava sama iz izdatih faktura, uz ručni unos, sa izvozom u PDF i Excel. Paket za knjigovođu: jedan folder sa KPO knjigom, spiskom i PDF-om svih dokumenata za godinu.
- **Pregled:** prihod po mesecima, trake do limita od 6 i 8 miliona, neplaćene fakture, rokovi u narednih 30 dana i preporuke (na primer kada jedan kupac pređe 70% prihoda).
- **Porezi:** iznosi sa poreskog rešenja, uplatnice sa QR kodom za svaki mesec (šifra 253), oznaka „plaćeno“ i podsetnik 7 dana pre roka i na dan roka. Sopstveni rokovi (komunalna taksa i drugo) i nalog za plaćanje sa QR kodom.
- **Kupci, Magacin i Sati rada:** baza kupaca sa istorijom dokumenata i ugovorima (podsetnik 30 i 7 dana pre isteka), katalog usluga i proizvoda sa stanjem zalihe i normativima, evidencija sati rada po klijentu iz koje nastaje faktura.
- **Alati:** test samostalnosti sa 9 kriterijuma, kalkulator poreza i doprinosa i spisak šifara plaćanja.
- **Više firmi** u jednoj aplikaciji, svaka sa svojim kupcima, brojevima i KPO knjigom.
- **Bočna traka:** sekcije se skupljaju i otvaraju klikom na naslov, uz kratku animaciju. Zatvorena sekcija u kojoj je otvoren ekran dobija tačku.
- Paket Poslovni sada sadrži sve iz paketa Lični i Paušal.

## v2.32.3 (2026-12-06)

- **Aplikacija se ponovo otvara sama kada ubacite karticu.** Posle više sati rada pozadinski deo koji prati čitač mogao je da prestane da primećuje karticu, pa se aplikacija nije otvarala. Sada svake dve sekunde proverava stvarno stanje čitača i odmah reaguje. Aplikacija se otvara i kada je kartica okrenuta naopako, da odmah vidite poruku da kartica ne može da se pročita.

## v2.32.2 (2026-12-06)

- **GitHub projekat se zove eisprava-macos.** Komanda za instalaciju je sada `curl -fsSL https://raw.githubusercontent.com/CodeIsVibing/eisprava-macos/main/install.sh | bash`. Starija adresa i dalje radi, pa se ranije instalirane verzije ažuriraju bez ikakve promene.

## v2.32.1 (2026-12-06)

- **Link ka stranici sa paketima** (dugme „Šta sadrži paket“ u aplikaciji i u emailu sa ključevima) vodi na queenofcompass.com/eisprava/, u skladu sa novim imenom. Ranije je vodio na adresu po imenu koje je bilo samo kandidat.

## v2.32.0 (2026-12-06)

- **Novo ime: eIsprava.** Aplikacija se do sada zvala „Čitač lične karte“. Ažuriranje je automatsko: stara aplikacija se uklanja iz foldera Applications, nova se otvara sama, a evidencija članova i vozila, podešavanja, licenca, dozvola za „Upiši u formu“ i prijava u Safari-ju ostaju. Ikonicu stare aplikacije u Dock-u zamenite novom.
- **Rezervna kopija evidencije** (Podešavanja > Podaci): članovi sa slikama, vozila, dolasci, članarine, brojač radnih naloga, zapamćena polja obrazaca i podsetnici za registraciju, u jednom fajlu zaštićenom lozinkom. Isti fajl prenosi evidenciju na drugi računar. Pri vraćanju kopije sadašnji podaci idu u Kantu.
- **Dnevnik obrade podataka** (Podešavanja > Podaci): beleži očitavanje, štampu, čuvanje fajlova i promene u evidenciji, sa vremenom, vrstom dokumenta, imenom i početnim slovom prezimena. JMBG se ne beleži. Izvoz u Excel; zapisi stariji od 12 meseci se brišu sami.
- **Izjava o obradi podataka:** gotov tekst za politiku privatnosti, oglasnu tablu ili inspekciju, sa dugmetom za kopiranje.
- **Proba u boji:** „Proba: još N dana“ je zelena od 30 do 16 dana, narandžasta od 15 do 6 i crvena od 5 do 0.
- **Licenca po računaru:** cene, ekran licence, email sa ključevima i stranica „Moja licenca“ govore o računaru umesto o Mac-u, jer ista licenca važi i za buduće verzije za druge sisteme.
- **Snimak kartice za razvoj** (`--dump`, `--dump --full`, `--dump-replay`, `--dump-anon`): čuva sve što kartica daje bez PIN-a, šifrovano, da bi se kartica koja je dostupna samo par sati (oružni list) kasnije koristila kao virtuelna. Komande za PIN, potpis i upis kartici se nikad ne šalju.

## v2.31.1 (2026-12-06)

- **Podešavanja:** svaki deo („Opšte“, „Čitanje i štampa“, „Portali“) ponovo ima svoju ikonicu i naziv. U v2.31.0 sva tri su izgledala kao „Opšte“. Promena pisma dok su Podešavanja otvorena menja tekst odmah, a ikonice ostaju.
- **Bočna traka:** u svakom delu stavke su poređane od najkraćeg naziva ka najdužem, na primer „Promena PIN-a“, „Potpis u oblaku“, „Prijava na portale“.

## v2.31.0 (2026-12-05)

- **Ćirilica je podrazumevano pismo.** Izbor pisma je samo u Podešavanjima (Cmd + zarez), a „Ћирилица“ i „Latinica“ su uvek napisani svojim pismom. Preklopnik pisma je uklonjen sa ekrana kartice i iz menija.
- **Ikonice u Podešavanjima se više ne gube** kada se pismo promeni dok su Podešavanja otvorena.
- **„Kvalifikovani sertifikat i u drugim programima“ je uključen podrazumevano**, pa Acrobat i LibreOffice odmah vide sertifikat za kvalifikovani potpis.
- **Veći pregled očitanih:** klik na „Očitano“ u bočnoj traci otvara tabelu svih kartica očitanih danas, sa pretragom, otvaranjem dvoklikom, uklanjanjem, izvozom u Excel i pražnjenjem liste.
- **Ćirilica ne prevodi imena:** nazivi programa (LibreOffice, iPhone, GitHub), ekstenzije fajlova (.pdf, .docx), valute (EUR, RSD), tablice, broj šasije, marka i model vozila ostaju napisani kao u originalu.
- **Primer Word šablona za preuzimanje:** dugme „Preuzmi primer…“ čuva jednostavan .docx (izjava za obrasce, ugovor o pružanju usluga za ugovore), dodaje ga na spisak i otvara za izmenu. Sopstveni Word šabloni sada postoje i na ekranu „Ugovori“, sa posebnim spiskom.
- **„Obrasci“ su u delu „Za firme“** u bočnoj traci, jer su deo paketa Poslovni.

## v2.30.0 (2026-12-05)

- **Radni nalog** (Obrasci za firme), za auto servise i vulkanizere: vozilo sa saobraćajne ili iz evidencije vozila, klijent (vlasnik sa saobraćajne se upisuje sam), telefon, kilometraža, prijavljeni kvar, izvršeni radovi, ugrađeni delovi, cena rada i delova sa zbirom. Broj naloga raste sam od poslednjeg odštampanog. Prazna polja ostaju kao linije za upis rukom. Potpisuju klijent i serviser.
- **Treba pozvati:** u evidenciji vozila spisak vlasnika kojima je servis za najviše 14 dana (ili je prošao) i kojima registracija ističe za najviše 30 dana. Dugme „Pozovi“ i „Poruka“ sa gotovim tekstom podsetnika idu preko telefona povezanog sa Mac-om; „Pozvan“ sklanja vozilo sa spiska na 7 dana.
- **Provera zaloge (APR):** dugme na ekranu saobraćajne i u evidenciji vozila kopira broj šasije i otvara pretragu registra založnog prava. Vodič „Promena vlasnika“ ima nov prvi korak: provera zaloge pre kupovine.
- **Brz izbor posla:** pri upisu dolaska klik na „Mali servis“, „Veliki servis“, „Gume“, „Kočnice“, „Pranje“ ili „Tehnički pregled“. Posle tehničkog pregleda registracija se produžava za godinu od starog datuma isteka, a podsetnik se pomera.
- **Ekran saobraćajne je pregledniji:** alati su podeljeni u tri dela: Registracija, Prodaja vozila, Servis i perionica.
- **Evidencija vozila:** rok registracije se upisuje i menja i iz podataka vozila, poziv vlasniku jednim klikom pored telefona, tabela bez horizontalnog klizača.

## v2.29.0 (2026-12-05)

- **Podsetnik za registraciju vozila** (paket Lični): na ekranu saobraćajne upišete jednom do kada važi registracija, sa nalepnice ili potvrde o registraciji. macOS vas podseća 30 i 7 dana pre isteka i na dan isteka, i kada je aplikacija zatvorena.
- **Evidencija vozila** (paket Poslovni), za auto servise, vulkanizere, perionice i tehničke preglede: vozilo se upisuje sa saobraćajne jednim klikom, a svaki dolazak sa kilometražom i opisom posla. Telefon vlasnika, napomena, zakazan sledeći servis, rok registracije, brojači (servis uskoro, servis prošao, registracija ističe), pretraga po tablicama bez obzira na razmake, filteri i izvoz vozila i dolazaka u Excel. JMBG vlasnika se ne čuva.
- **Rent-a-car ugovor** (Obrasci za firme): firma kao davalac, korisnik sa lične karte, vozilo sa saobraćajne, broj i rok vozačke dozvole (vozačka nema čip koji se čita), period, cena, depozit, kilometraža, gorivo, dozvoljena kilometraža, vožnja u inostranstvu i oštećenja pri preuzimanju.
- **Zapisnik o primopredaji vozila** (Ugovori): kilometraža, gorivo, ključevi, oprema i oštećenja, uz najam, prodaju ili servis.
- **Promena vlasnika: korak po korak:** vodič sa ekrana saobraćajne i iz ugovora o kupoprodaji vozila (overa potpisa, porez na prenos apsolutnih prava, osiguranje, MUP).
- **Potpisi u ugovorima ostaju sa tekstom:** potpisni blok i poslednji član ugovora više se ne razdvajaju na dve strane.

## v2.28.0 (2026-12-05)

- **Prozor se otvara tamo gde je zatvoren.** Stara sačuvana pozicija iz verzija 2.25 do 2.27 je pregazila tačnu, pa se prozor vraćao na ekran laptopa. Aplikacija sada sama pamti mesto i veličinu prozora, a ako taj ekran više nije priključen, prozor se otvara na glavnom ekranu.
- **Jasnija bočna traka.** Stavke su grupisane po onome što korisnik želi da uradi: „Moja lična karta“ (prijava na portale, promena PIN-a, potpis u oblaku), „Dokumenti“ (potpiši dokument, proveri potpis, ugovori, obrasci za firme) i „Za firme“ (prijava gosta, evidencija članova, upiši u formu). „Čitač“ je sada „Kartica u čitaču“, a „Elektronski potpis“ i „Provera potpisa“ su „Potpiši dokument“ i „Proveri potpis“.
- **Saobraćajna dozvola:** nove kartice imaju upisan rok sa godinom 9999, što je aplikacija prikazivala kao datum. Sada piše „Saobraćajna bez roka važenja“, a stara kartica sa datumom se više ne prikazuje kao istekla. Na ekranu saobraćajne su dugmad „Ugovor o kupoprodaji vozila“ i „Komisiona prodaja“ (vozilo je već upisano) i „Kopiraj broj šasije“.
- **Upiši u formu sa saobraćajne:** ⌃⌥V kuca i podatke vozila (registarska oznaka, marka, model, broj šasije, broj motora, godina proizvodnje, vlasnik…), sa posebnim spiskom polja i redosledom.
- **Word šabloni sa podacima vozila:** oznake kao {{registarska_oznaka}}, {{marka}}, {{broj_sasije}}, {{vlasnik}}. Podaci o osobi dolaze sa poslednje očitane lične karte, a o vozilu sa poslednje očitane saobraćajne, pa jedan dokument može da ima oboje.
- **Ćirilica:** ime čitača, izdavalac sertifikata i nazivi formata (docx, RTF, HTML) ostaju latinicom umesto da se pretvaraju u „Генериц ЕМВ“. Naslov prozora prati izabrano pismo.

## v2.27.0 (2026-12-05)

- **Članarina u evidenciji članova:** svaki član dobija datum do kog mu važi članarina. Meni „Članarina“ produžava za 1, 3, 6 ili 12 meseci (od dana posle trenutnog isteka, ili od danas ako je istekla) ili postavlja tačan datum. Kad se ubaci kartica, odmah se vidi „Članarina važi do …“ zeleno, narandžasto ako ističe za 7 dana, ili crveno „Članarina istekla“, uz zvučni signal. Nova kolona u tabeli, filter po članarini i brojači istekle i članarine koja uskoro ističe.
- **Izvoz evidencije u Excel:** dugme „Izvezi“ čuva članove ili sve njihove dolaske kao CSV tabelu, po trenutnoj pretrazi i filterima.
- **Sopstveni Word šabloni** (Obrasci za firme): firma ubaci svoj .docx sa oznakama kao {{ime}}, {{prezime}}, {{jmbg}}, {{datum_rodjenja}}, {{danas}}, a aplikacija napravi nov popunjen dokument sa podacima sa kartice. Šablon ostaje nepromenjen. Radi i kada Word podeli oznaku na više delova; nepoznate oznake aplikacija navede.
- **Kvalifikovani sertifikat i u drugim programima** (Podešavanja > Portali): kod ličnih karata sa dva sertifikata Acrobat i drugi programi vide i sertifikat za kvalifikovani potpis. Podrazumevano isključeno, jer pregledači tada pitaju koji sertifikat da koriste.
- **Moja licenca na webu:** stranica na kojoj kupac upiše ključ i vidi paket, rok i Mac na kom je ključ aktiviran, i oslobodi ključ sa Mac-a koji više ne koristi. Dugme u aplikaciji, na ekranu licence. Poruka za ključ aktiviran na drugom Mac-u sada vodi na tu stranicu.

## v2.26.1 (2026-12-05)

- **Upiši u formu:** izabrana polja se vide u jednom redu, a spisak za uključivanje, isključivanje i redosled polja otvara se dugmetom „Promeni polja“. „Probajte ovde“ je sada „Probno polje“, sa objašnjenjem čemu služi.
- **Acrobat:** potvrđeno da Acrobat Reader na Mac-u vidi sertifikat sa lične karte preko drajvera aplikacije (Mac Keychain Store).

## v2.26.0 (2026-12-05)

- **Evidencija članova** (ranije „Korisnici“): na vrhu ekrana je kartica iz čitača, sa fotografijom, imenom i podatkom da li je osoba član. Dok je ekran otvoren, dolazak člana se beleži sam čim se kartica očita, a nova osoba se upisuje dugmetom „Upiši člana“. Upisan ili zabeležen član se odmah označi u tabeli. Dugme sa ekrana kartice je premešteno ovde.
- **Obrasci za firme:** pun naziv u bočnoj traci (ranije „Obrasci“).
- **Prijava u pregledaču posle ubacivanja kartice:** drajver za karticu je odustajao posle 8 sekundi ako je aplikacija u tom trenutku čitala karticu, pa starija lična karta nije bila vidljiva u Safari-ju, Chrome-u, Brave-u i Acrobat-u dok se ne izvadi i ponovo ubaci. Drajver sada čeka do 25 sekundi, a aplikacija posle čitanja pravi pauzu da drajver dobije karticu.

## v2.25.0 (2026-12-04)

- **Evidencija korisnika (paket Poslovni):** za teretane, klubove i biblioteke. Posle očitavanja lične karte dugme „Unesi korisnika“ upisuje osobu ili beleži novi dolazak, a aplikacija odmah kaže da li je korisnik nov ili postojeći (od kada je upisan, broj dolazaka, poslednji dolazak). Ekran „Korisnici“ prikazuje sve korisnike sa fotografijama, pretragom po imenu, prezimenu, mestu i ostalim podacima, filterima po polu i periodu dolaska, statistikom (ukupno, novi ovog meseca, dolasci danas i ove nedelje, muškarci i žene, prosečne godine) i grafikonima dolazaka i starosnih grupa. JMBG se ne čuva; korisnik se prepoznaje po otisku JMBG-a.
- **Prozor u prvom planu:** pri pokretanju i pri ubacivanju kartice aplikacija dolazi ispred ostalih programa. Izuzetak: ako je ⌃⌥V korišćen u poslednjih 10 minuta ili je otvoren panel za prijavu gosta, ostaje u pozadini da ne prekida rad u drugom programu.
- **Prozor pamti mesto i veličinu** i otvara se tamo gde je zatvoren.
- **macOS 13 (Ventura):** aplikacija sada radi i na macOS 13.
- **Izveštaji:** automatski izveštaj se šalje samo za čitač koji aplikacija ne prepoznaje. Kartica koja ne odgovara ili nepoznata kartica više ne šalju izveštaj.

## v2.24.0 (2026-12-04)

- **Upiši u formu (paket Poslovni):** u bilo kom programu ili na sajtu kliknite u prvo polje formulara i pritisnite ⌃⌥V. Aplikacija ukuca podatke sa poslednje očitane kartice, polje po polje, sa Tab-om (ili Enter-om) između polja. Polja i njihov redosled se biraju na ekranu „Upiši u formu“, gde postoji i probno polje. Datumi se kucaju bez tačke na kraju. Traži dozvolu za Pristupačnost u Podešavanjima sistema, jednom.
- **ePorezi, PIN u aplikaciji:** ako polje za PIN na stranici ePorezi ostavite prazno, aplikacija traži PIN u svom prozoru, pa PIN ne prolazi kroz web stranicu.
- **README:** odeljak „Zašto ova aplikacija“ i opis novih funkcija.

## v2.23.0 (2026-12-04)

- **Obrasci za firme (paket Poslovni):** novi ekran „Obrasci“ u grupi „Za firme“ sa sedam obrazaca. Podaci sa lične karte se upisuju sami, a naziv firme i ime službenika se pamte za sledeći put.
  - Identifikacija stranke za obveznike Zakona o sprečavanju pranja novca: svi podaci sa lične karte, fotografija, datum i vreme identifikacije, ko je izvršio identifikaciju i izjava stranke da li je funkcioner.
  - Otkupni list za otkup zlata, sekundarnih sirovina i polovne robe: podaci prodavca, roba, iznos, isplata u gotovini ili na račun.
  - Pristupnica za teretane, klubove, udruženja i biblioteke, sa saglasnošću za obradu podataka. Namerno bez JMBG-a i broja lične karte.
  - Prijava kandidata za auto školu, sa kategorijom i kontaktom.
  - Prijava sezonskog radnika, sa poslom i periodom rada.
  - Ugovor o privremenim i povremenim poslovima (do 120 radnih dana u godini).
  - Komisiona prodaja vozila za auto placeve, sa podacima iz saobraćajne.
- **Uklanjanje aplikacije:** Podešavanja > Opšte > „Ukloni aplikaciju sa ovog Mac-a“. Briše drajver za karticu u pregledačima, podešavanje Firefox-a, otvaranje pri ubacivanju kartice, podešavanja i listu očitanih, a aplikaciju premešta u Kantu. Licencni ključ se oslobađa za drugi Mac, a server beleži da je aplikacija uklonjena i šalje nam obaveštenje.
- **Zaštita probe:** proba od 30 dana se vezuje za Mac na serveru i ne obnavlja se ponovnom instalacijom ni brisanjem podešavanja. Bez ijedne veze sa serverom proba traje 2 dana, a vraćanje sata unazad ne produžava ni probu ni paket.

## v2.22.0 (2026-12-03)

- **„Elektronski potpis“:** ekran za potpis dokumenata ličnom kartom se sada tako zove (ranije „Potpiši dokumente“). Državni potpis u oblaku ostaje pod „Potpis u oblaku“.
- **Izgled:** u Podešavanjima (Opšte) bira se „Kao sistem“, „Svetla“ ili „Tamna“. Podrazumevano aplikacija prati macOS.
- **Pregled proba:** uz oznaku Mac-a server sada beleži model Mac-a, verziju macOS-a i aplikacije i dan poslednjeg javljanja. Tako se vidi koliko Mac-ova je počelo probu, kome je istekla i ko ima paket. Lični podaci se ne šalju; ekran „Licenca“ to navodi.

## v2.21.0 (2026-12-03)

- **Licenca i 30 dana probe.** Svaki Mac dobija 30 dana svih funkcija. Posle toga čitanje kartica, prikaz, štampa, PDF i kopiranje ostaju besplatni zauvek, a ostalo otključava ključ za paket Lični ili Poslovni. Ekran „Licenca“ (dole u bočnoj traci) pokazuje probu ili paket, prima ključ, odjavljuje Mac radi prenosa ključa na drugi Mac i prikazuje šta je u kom paketu. Zaključane stavke imaju katanac, a njihov ekran nudi unos ključa i stranicu sa paketima. Ključ se proverava na serveru jednom, a posle radi i bez interneta (potpisan odgovor servera). Mac se prepoznaje po otisku hardverske oznake, bez ličnih podataka.
- **Podešavanja (Cmd + zarez):** pismo (latinica ili ćirilica), otvaranje aplikacije pri ubacivanju kartice, automatski izveštaji, štampa odmah po čitanju, lista očitanih i ePorezi bez SmartBox-a su na jednom mestu, u tri kartice. Iz menija File su uklonjeni; tamo ostaju izvoz u Excel i brza promena pisma (Cmd + Shift + L).
- **Novi raspored bočne trake:** „Prijava i kartica“, „Dokumenti“ i „Za firme“. „Elektronski potpis“ se sada zove „Potpis u oblaku“, a „Prijava na eUpravu“ je „Prijava na portale“. Licenca i „Predlog ili poruka“ su dole, pored dugmeta za podešavanja.
- **Firma kao ugovorna strana:** u ugovorima sa dve strane strana može da bude firma ili preduzetnik („Zastupa firmu“). Lična karta je zastupnikova, a upisuju se naziv, sedište, PIB, matični broj i funkcija zastupnika. PIB se proverava po kontrolnoj cifri.
- **Četiri nova šablona:** ugovor o delu, zakup poslovnog prostora, najam vozila (sa saobraćajnom) i saglasnost za putovanje deteta u inostranstvo. Ukupno 14 šablona.
- **Opisi na hover:** dugmad, polja, prekidači i stavke bočne trake imaju kratko objašnjenje kada se zadrži miš.

## v2.20.0 (2026-12-02)

- **ePorezi bez programa SmartBox:** dok je aplikacija otvorena, ePorezi koristi ličnu kartu preko nje, za prijavu i potpis poreskih prijava. Nije potreban SmartBox, Java ni dodatni modul. PIN se unosi na stranici ePorezi; aplikacija nikad ne koristi poslednji pokušaj. Odeljak „ePorezi“ na ekranu prijave pokazuje stanje; uključuje se i isključuje u meniju File.
- **Ispravka: kartica blokirana posle ubacivanja.** Sistemski drajver kartice je ponekad čekao karticu bez ograničenja i dugo je držao zauzetom, pa ni aplikacija ni drugi programi nisu mogli da je čitaju. Sada čeka najviše 8 sekundi, a zatim oslobađa karticu.

## v2.19.0 (2026-12-02)

- **Vremenski žig na potpisu** (podrazumevano uključeno): nezavisna služba (DigiCert, rezervno FreeTSA) potvrđuje tačno vreme potpisa, pa potpis ostaje proverljiv i posle isteka sertifikata. Šalje se samo otisak potpisa, ne i dokument. Bez interneta dokument se potpisuje bez žiga, uz napomenu.
- **Pet novih šablona ugovora:** priznanica, kapara (sa pravilima ZOO o kapari), poklon (uz napomenu o porezu na poklon), ovlašćenje za upravljanje vozilom (i u inostranstvu, sa saobraćajnom) i zapisnik o primopredaji stana (ključevi, brojila, stanje stana). Ukupno 10 šablona.
- **Ugovori:** poslednje korišćeni šablon je uvek prvi, pa vremenom na vrhu ostaju oni koje taj Mac najviše koristi.

## v2.18.3 (2026-12-02)

- Pretraga u bočnoj traci se pojavljuje tek kada lista očitanih postane duža od prostora i dobije skrol.
- Forma za poruke: „sa istog uređaja“ umesto „sa istog Mac-a“.
- Email sa ključevima: umesto spiska funkcija, svaki paket ima dugme „Šta sadrži paket …“ ka stranici o paketima; naslov bez broja ključeva.

## v2.18.2 (2026-12-02)

- Worker za poruke: šablon emaila sa licencnim ključevima (ključevi po paketima, opis paketa, uputstvo za aktivaciju, pregled porudžbine sa popustom) i zaštićena ruta za probno slanje. Ime aplikacije u emailovima više se ne piše velikim slovima. Aplikacija se ne menja.
- ROADMAP: paketi i cene, odluke o prodaji i kandidati za ime.

## v2.18.1 (2026-12-02)

- Poruke podrške: kratak naslov sa imenom pošiljaoca („Poruka od kupac“), bez dugmeta za odgovor (odgovor ide preko „Reply“), a Mac je opisan čitljivo, na primer „MacBook Air · Apple M1 (MacBookAir10,1)“, bez serijskog broja.

## v2.18.0 (2026-12-01)

- **Automatski izveštaj o nepoznatom čitaču ili kartici:** kada kartica nije prepoznata, kada ista kartica više puta ne odgovara u čitaču ili kada je na USB-u uređaj koji liči na čitač a macOS ga ne vidi, aplikacija sama šalje tehnički izveštaj (naziv čitača, ATR, odgovori kartice, USB oznake). Svaki problem se šalje jednom po Mac-u. Podaci sa kartice se ne šalju. Isključuje se u meniju File.
- **Poruke stižu pregledno:** naslov sa vrstom poruke i početkom teksta, poruka istaknuta, dugme „Odgovori“, tabela sa verzijom, Mac-om i oznakom instalacije, tehnički podaci odvojeno.
- **Repozitorijum:** iz istorije su uklonjeni keš fajl Cloudflare alata i `.DS_Store`.

## v2.17.0 (2026-12-01)

- **Čitanje kartica posle zamene:** kada sistemski drajver kartice na trenutak zauzme čitač, čitanje se ponavlja do 3 puta umesto da odmah padne. Kartica zamenjena usred čitanja više ne ostaje neočitana: svako ubacivanje ima svoj redni broj i rezultat prethodne kartice se odbacuje.
- **Ugovori:** posle upisa kartice stoji korak „Izvadite karticu“ dok se kartica ne izvadi, pa tek onda „Ubacite ličnu kartu: kupac“. Greška u čitanju i kartica koja ne odgovara se sada vide i na ovom ekranu, uz „Pokušaj ponovo“. Prijava gosta takođe prikazuje grešku.
- **Ugovori, usklađeno sa propisima:** zajam od 10.000 evra i više nosi upozorenje (solemnizacija kod javnog beležnika, isplata preko računa) i ugovor tada predviđa uplatu na račun. Kupoprodaja vozila: kupac se obavezuje da promenu vlasništva izvrši u zakonskom roku. Zakup stana: napomena o prijavi prihoda od zakupa Poreskoj upravi.
- **Provera potpisa:** kada dokument ima više potpisa, na vrhu piše koliko ih je i koji pokriva trenutnu verziju; svaki potpis ima oznaku „Važi za trenutnu verziju dokumenta“ ili „Dat na raniju verziju dokumenta“.
- **Poruke:** uz svaku poruku ide nasumična oznaka instalacije (bez ličnih podataka), vidljiva i u formi.

## v2.16.1 (2026-12-01)

- Repozitorijum: uklonjen keš fajl Cloudflare alata (`worker/.cloudflare/`) koji je slučajno ušao u v2.16.0, i dodat u `.gitignore`. Aplikacija se ne menja.

## v2.16.0 (2026-12-01)

- **Ispravka:** kartica ubačena dok je otvoren ekran „Ugovori“ (ili bilo koji drugi) ponekad nije bila pročitana, a čitač je ostajao narandžast. Promene stanja čitača se sada obrađuju tačno redom, a aplikacija na 2 sekunde poredi svoj prikaz sa stvarnim stanjem čitača i ponovo se povezuje ako se razlikuju.
- **Lista „Očitano“:** ista kartica sa istim podacima pojavljuje se samo jednom; kada se ponovo očita, ide na vrh liste. Uz vrstu dokumenta piše i vreme čitanja.
- **Zaštita potpisanog PDF-a:** prvi potpis na dokumentu ga i overava (DocMDP): sadržaj više ne sme da se menja, dozvoljeni su samo novi potpisi (na primer druge strane u ugovoru). Dokument overen bez prava na nove potpise aplikacija odbija da potpiše.
- **Provera potpisa:** verzija dokumenta u trenutku potpisa se poredi sa današnjim fajlom, strana po strana (tekst i izgled). Razlikuje se: dodat samo novi potpis, dodati komentari ili drugi podaci, menjan sadržaj strana (crveno). Prikazuje se i datum izmene upisan u fajl i da li je dokument overen.
- **Ugovori:** valuta USD (iznos slovima u američkim dolarima). Aplikacija pamti mesto zaključenja i valutu; „Potpiši dokumente“ pamti razlog potpisa.
- **Predlog ili poruka:** forma za predloge i poruke, šalje se direktno iz aplikacije. Kada čitač ili kartica nisu prepoznati, dugme „Pošalji izveštaj“ šalje tehničke podatke (čitač, ATR, odgovori kartice, USB podaci čitača), bez podataka sa kartice.

## v2.15.0 (2026-12-01)

- **Potpiši dokumente:** više dokumenata odjednom, jednim PIN-om („Potpiši sve“). Pored PDF-a prima Word (.docx, .doc), OpenDocument (.odt), RTF, TXT, Markdown i HTML: dokument se pretvara u PDF pa potpisuje. Svaka potpisana kopija se čuva pored originala i proverava. Pogrešan PIN odmah zaustavlja ceo niz, PIN se nikad ne ponavlja.
- **Prikaži potpis na stranici** (podrazumevano uključeno): pečat sa imenom, datumom i vrstom potpisa, dole desno na poslednjoj strani. Vidi se u svakom programu i na papiru, a ulazi u potpisani sadržaj.
- **Ugovori:** pet šablona (kupoprodaja vozila, kupoprodaja stvari, zakup stana, zajam novca, punomoćje). Ubacite kartice bilo kojim redom; strane i vozilo se upisuju sami, uz prikaz koraka. Iznos se ispisuje i slovima. Upozorenje ako prodavac nije vlasnik upisan u saobraćajnoj. Štampa u potrebnom broju primeraka, PDF i pregled.
- **Prijava gosta:** podaci sa lične karte redom kojim ih traži forma eTurista. Klik kopira podatak i označava sledeći. Plutajući prozor ostaje iznad pregledača i ne preuzima fokus.
- „Štampaj odmah po čitanju kartice“ radi samo na ekranu čitača, pa ugovori i prijava gosta ne štampaju kartice.

## v2.14.0 (2026-12-01)

- Nova opcija „Štampaj odmah po čitanju“ (ispod dugmeta „Štampaj“ i u meniju File). Kada je uključena, svaka ubačena kartica se odmah štampa na podrazumevanom štampaču, bez klika i bez prozora za štampu. Namenjeno šalterima i kancelarijama koje štampaju svaku karticu. Ako Mac nema podrazumevani štampač, otvara se uobičajeni prozor za štampu.

## v2.13.2 (2026-12-01)

- Keychain: Safari pamti jednu ličnu kartu za prijavu, vlasnikovu (prva očitana na ovom Mac-u). Čitanje kartica drugih ljudi (klijenti, gosti) više nikad ne dira keychain, pa macOS ne traži lozinku ni kada se u toku dana očita mnogo različitih kartica.
- Na ekranu prijave piše koju karticu Safari koristi, uz dugme „Koristi karticu: …“ za promenu na karticu iz čitača. Chrome, Brave i Edge i dalje rade sa bilo kojom karticom, bez keychain-a.

## v2.13.1 (2026-12-01)

- Bočna traka: „Alati“ su iznad liste „Očitano“ i ostaju na mestu, a lista očitanih ima svoj skrol. Ikonice su poravnate.
- Posle potpisa piše „Uspešno potpisano“ i šta je aplikacija proverila, koja je potpisana kopija, a da je original ostao nepromenjen. Dugmad otvaraju potpisanu kopiju i tako se i zovu.
- Keychain: izbor sertifikata za Safari se upisuje samo kada se ubaci druga kartica. Ranije se upisivao posle svakog čitanja, pa je macOS posle svakog ažuriranja tražio lozinku keychain-a.
- Ćirilica: imena programa sa padežnim nastavkom (Finderu, Safariju) ostaju latinicom.

## v2.13.0 (2026-12-01)

- Pismo cele aplikacije: izbor „Ćirilica / Latinica“ sada menja ceo interfejs, podatke sa kartice, štampu i PDF. Isto podešavanje je i u meniju (Ćirilica). Imena programa (Safari, Firefox, ConsentID…), adrese sajtova i imena fajlova ostaju latinicom. Kopiranje podataka kopira ih onako kako piše na ekranu.
- Kada se ubaci kartica, aplikacija se otvara i dolazi u prvi plan i kada već radi u pozadini, pa se odmah vidi da čita karticu. Isključuje se u meniju „Otvori aplikaciju kada se ubaci kartica“.
- Broj preostalih PIN pokušaja se vidi za karticu koja je u čitaču i kada se otvori iz liste „Očitano“. Čitanje brojača i sertifikata pokušava ponovo dok drajver ne oslobodi čitač, i jedno ne zavisi od drugog.
- „Isprazni listu“ više ne sklanja karticu koja je trenutno u čitaču.
- Na ekranu prijave ceo red „Firefox (opciono)“ otvara i zatvara odeljak. Uz sistemski drajver piše preporuka pregledača i zašto Firefox ide posebno.
- Za potpis PDF-a aplikacija bira kvalifikovani sertifikat kada kartica ima dva.

## v2.12.0 (2026-12-01)

- Novi ekran „Potpiši PDF“: potpis PDF-a sertifikatom sa lične karte, direktno u aplikaciji. Tri koraka: dokument, lična karta, PIN. Original ostaje nepromenjen, a potpisana kopija se čuva pored njega kao „ime-potpisan.pdf“.
- Potpis je u PAdES formatu (ETSI.CAdES.detached), koji prepoznaju Adobe Reader i ostali alati. Dodaje se kao nov potpis, pa raniji potpisi u dokumentu ostaju važeći.
- Kada kartica ima dva sertifikata, aplikacija bira onaj namenjen potpisu. Ako sertifikat nema tu namenu, aplikacija to jasno kaže i predlaže potpis u oblaku.
- PIN se unosi u aplikaciji i nikad se ne šalje kartici kada je ostao samo jedan pokušaj.
- Posle potpisa aplikacija sama proverava potpisan fajl pre čuvanja.
- Ekran „Elektronski potpis“ ima prečicu ka potpisivanju ličnom kartom.

## v2.11.0 (2026-12-01)

- Novi ekran „Provera potpisa“: prevucite potpisan PDF i aplikacija pokazuje ko ga je potpisao, kada, ko je izdao sertifikat i da li je dokument menjan posle potpisa. Radi i za PDF sa više potpisa i za vremenske žigove.
- Prepoznaje kvalifikovane izdavaoce iz Srbije: MUP (lična karta, sertifikati CA 3 i CA 4), Kancelariju za IT i eUpravu (potpis u oblaku) i Poštu. Sertifikati su preuzeti sa njihovih zvaničnih sajtova i provereni po objavljenim otiscima.
- Jasne poruke za svaki slučaj: potpis ispravan, dokument menjan posle potpisa, dokument dopunjen posle potpisa, izdavalac nepoznat, sertifikat opozvan ili istekao posle potpisa.
- Provera koristi samo macOS (CMS i SecTrust), bez dodatnih programa. Opoziv sertifikata se proverava preko interneta kada je veza dostupna.

## v2.10.0 (2026-12-01)

- Ekran lične karte ima novi deo „Prijava na eUpravu“: do kada važi sertifikat na čipu i koliko je PIN pokušaja preostalo. Podaci se čitaju direktno sa kartice; brojač PIN-a se čita bez trošenja pokušaja.
- Upozorenje pre isteka: 30 dana pre isteka sertifikata aplikacija prikazuje upozorenje i objašnjava gde se produžava. Dugme „Podseti me pre isteka“ zakazuje macOS obaveštenja 30 i 7 dana pre isteka, i kada je aplikacija zatvorena.
- Kada ostanu 2 ili 1 PIN pokušaj, ili kada je PIN zaključan, aplikacija objašnjava šta to znači i šta da se uradi.
- Na ekranu „Elektronski potpis“ je novi vodič „Šta mi treba?“ za najčešće probleme: potpis telefonom bez čitača, promena telefona, greška u aplikaciji ConsentID, dugme za potpis koje ne reaguje, istekao sertifikat, zaključan PIN, rad bez čitača.
- Sertifikati se čuvaju u listi očitanih, pa se rok vidi i kasnije, bez kartice u čitaču.

## v2.9.3 (2026-12-01)

- Ispravka: duga lista „Očitano“ se prikazivala preko broja verzije i dugmeta za ažuriranje na dnu leve kolone. Podnožje sada ima svoju pozadinu, pa se lista završava iznad njega.

## v2.9.2 (2026-12-01)

- Lista „Očitano“ ima dugme „Isprazni“ u zaglavlju. Pre brisanja aplikacija traži potvrdu, jer obrisana lista ne može da se vrati.
- Desni klik na očitani dokument nudi „Ukloni sa liste“ (samo taj dokument) i „Isprazni listu…“.

## v2.9.1 (2026-11-30)

- Ispravka: posle ažuriranja macOS je tražio lozinku keychain-a za „https://prijavas.eid.gov.rs/“. Aplikacija sada ima stalan identitet potpisa (po ID-ju aplikacije umesto po otisku build-a), pa keychain prepoznaje i nove verzije. Posle ove verzije prozor se pojavljuje još jednom; izaberite „Always Allow“.

## v2.9.0 (2026-11-30)

- Aplikacija se sama otvara kada se ubaci kartica, i kada je bila zatvorena. Radi preko malog pozadinskog procesa `citac-licne-karte-macos-card-watcher` (LaunchAgent `rs.citac-licne-karte-macos.card-watcher`), koji samo čeka događaj iz čitača i ne troši bateriju. Ako je aplikacija već otvorena, ne izlazi ispred drugih prozora. Isključuje se u meniju File, stavka „Otvori aplikaciju kada se ubaci kartica“.
- Ispravka: aplikacija povremeno nije reagovala (točkić za učitavanje). Provera stanja drajvera i Firefox-a i traženje sertifikata u keychain-u sada rade u pozadini, ne na glavnoj niti.

## v2.8.0 (2026-11-30)

- Nov ekran „Elektronski potpis“: vodi kroz besplatan kvalifikovani potpis u oblaku (cloud.eid.gov.rs), uz korake za prvo podešavanje i za potpisivanje. Prijava tamo radi ličnom kartom preko aplikacije ili aplikacijom ConsentID.
- Stavke u levoj traci imaju meko isticanje na prelazu mišem.

## v2.7.0 (2026-11-30)

- Ekran „Prijava ličnom kartom“ prerađen: prijava radi u svakom pregledaču, a Firefox je opcioni deo. Portali (eUprava, ePorezi, eFaktura, eID) se otvaraju u podrazumevanom pregledaču.
- „Bez prozora za izbor sertifikata“ je podrazumevano uključeno i posle svakog čitanja lične karte se usmerava na sertifikat te kartice.
- ePorezi dodat među portale: prijava kvalifikovanim sertifikatom ide preko eid.gov.rs.
- Lista očitanih: pretraga (ime, JMBG, adresa, broj dokumenta; latinica nalazi i ćirilicu) i čuvanje do kraja dana. Liste od prethodnih dana se brišu pri pokretanju. Isključuje se u meniju „Čuvaj listu očitanih do kraja dana“.
- Nova dugmad sa mekim hover efektom (posvetljenje, blaga senka, 0,3 s) i reakcijom na pritisak. Glavno dugme je uvek plavo.
- „Pismo štampe“ umesto „Štampa“, sa objašnjenjem na prelazu mišem.
- Zdravstvena knjižica: link vodi na novu RFZO stranicu za proveru overe, uz dugmad za kopiranje broja kartice i LBO-a.

## v2.6.0 (2026-11-30)

- Prijava bez izbora sertifikata: nov prekidač na ekranu „Prijava na eUpravu“. Za eid.gov.rs upisuje automatski izbor sertifikata sa lične karte za Brave, Chrome, Edge i Vivaldi (pravilo `AutoSelectCertificateForUrls`) i za Safari (keychain identity preference). Pregledač posle toga traži samo PIN.
- Drajver na karticama sa dva sertifikata nudi samo sertifikat za prijavu. Sertifikat za kvalifikovani potpis (non-repudiation) se ne prikazuje u pregledačima.
- Uzak prozor: „Sačuvaj PDF“ i „Kopiraj sve“ postaju ikone, a izbor pisma „Ćir / Lat“, umesto skraćenih natpisa.

## v2.5.0 (2026-11-30)

- Deo za ažuriranje je zakačen na dno leve strane i uvek je iste visine: status u prvom redu, dugme u drugom.
- Kada se kartica izvadi ili se čitač isključi, desni deo se prazni i prikazuje uputstvo za ubacivanje kartice. Očitani dokumenti ostaju u listi „Očitano“ levo.

## v2.4.0 (2026-11-30)

- Ažuriranje bez lozinke: aplikacija pripada korisniku, pa „Ažuriraj“ i komanda iz Terminala menjaju aplikaciju bez lozinke kad je Firefox već podešen. Lozinka se traži samo za prvo podešavanje Firefox-a ili novi modul.
- Kada je lozinka potrebna, „Ažuriraj“ prikazuje macOS prozor za lozinku i nastavlja.
- `install.sh` posle instalacije kao administrator vraća vlasništvo nad aplikacijom korisniku.
- Ispravka: ako preuzimanje sa GitHub-a ne uspe, ažuriranje to prijavljuje umesto da tiho ponovo otvori staru verziju.
- Za razvoj: `deploy-local.sh` instalira novi build na ovaj Mac, a `--auto-update` pokreće isto ažuriranje kao dugme.

## v2.3.0 (2026-11-30)

- Čitanje saobraćajne dozvole sa čipom: registarska oznaka, vlasnik, korisnik, podaci o vozilu (marka, model, šasija, motor, mase, gorivo, mesta) i rok važenja. Štampa, PDF i CSV rade kao za ličnu kartu.
- Upozorenje za istek važi i za saobraćajnu dozvolu.
- Protokol i BER format preuzeti iz projekta Baš Čelik (MIT). Samoprovera pokriva saobraćajnu na virtuelnoj kartici; prava saobraćajna još nije testirana.

## v2.2.0 (2026-11-30)

- Dugme „Proveri ažuriranja“ je stalno vidljivo u bočnoj traci (sekcija „Aplikacija“), a stavka „Proveri ažuriranja…“ je i u meniju aplikacije.
- Provera nove verzije na GitHub-u prikazuje stanje: provera u toku, najnovija verzija, nova verzija, greška bez interneta.
- Kada postoji nova verzija: dugme „Ažuriraj“ i „Šta je novo“ sa beleškama iz GitHub release-a.
- Automatska provera pri pokretanju i kada se aplikacija vrati u prvi plan posle 6 sati.
- Ispravka: ažuriranje iz aplikacije više ne gasi aplikaciju pre ponovnog otvaranja.
- Bočna traka je uvek otvorena pri pokretanju.

## v2.1.1 (2026-11-30)

- Ispravka važna za bezbednost PIN-a: drajver za Safari, Chrome i Brave sada pre slanja PIN-a sam bira aplikaciju za potpis na kartici. U v2.1.0 je PIN mogao da ode dok je na kartici bila izabrana aplikacija sa ličnim podacima (na primer posle čitanja u aplikaciji), pa ga je kartica odbijala i trošila pokušaj.
- Drajver nikad ne šalje PIN kada je kartici ostao jedan pokušaj ili nijedan. Poslednji pokušaj uvek ostaje korisniku, za Firefox ili za promenu PIN-a u aplikaciji.
- Kada izbor aplikacije na kartici nije više važeći, drajver ponovo traži PIN, umesto da prijavi grešku.

## v2.1.0 (2026-11-29)

- Prijava ličnom kartom u Safari-ju, Chrome-u i Brave-u: aplikacija sada nosi sistemski drajver za karticu (CryptoTokenKit ekstenzija, ad-hoc potpis, bez Apple Developer naloga).
- Drajver čita sertifikate i ključeve iz PKCS#15 dela kartice, traži PIN preko macOS prozora i potpisuje na kartici. Padding (PKCS#1 v1.5 i PSS za TLS 1.3) radi macOS.
- `install.sh` registruje drajver za korisnika, a aplikacija ga registruje i pri svakom pokretanju.
- Ekran „Prijava na eUpravu“ prikazuje i stanje sistemskog drajvera.
- `--probe` režim: čita pravu karticu i ispisuje samo nazive polja i maskirane vrednosti, za podršku korisnicima.
- Potvrđeno na pravoj kartici (ATR "SCE 8.0-C2V0"): čitanje svih polja i fotografije, provera PIN brojača, macOS dodaje token sa sertifikatom sa kartice.

## v2.0.0 (2026-11-29)

- Nova Mac aplikacija **Čitač lične karte** (Apple Silicon i Intel, macOS 14+), instalira se istom komandom iz Terminala.
- Čita ličnu kartu (sve vrste od 2008, uključujući kartu za strance i dozvolu za boravak) i zdravstvenu knjižicu čim se kartica ubaci. Svaki korak čitanja se vidi na ekranu.
- Štampa i PDF u rasporedu zvaničnog izveštaja, nazivi polja na ćirilici ili latinici.
- Kopiranje podataka jednim klikom, lista očitanih dokumenata i izvoz u Excel (CSV).
- Upozorenje kada dokument uskoro ističe ili je istekao.
- Provera i podešavanje Firefox-a za eUpravu i eFakturu jednim klikom, uz dugmad za portale.
- Promena PIN-a lične karte sa prikazom preostalih pokušaja.
- Provera nove verzije i ažuriranje iz aplikacije.
- `install.sh` preuzima aplikaciju iz GitHub release-a, proverava SHA-256 otisak i potpis, pa podešava Firefox. Modul srb-id-pkcs11 v0.6.0 je sada deo aplikacije.
- Protokol kartica preuzet iz projekta Baš Čelik (MIT), licence u `LICENSE-THIRD-PARTY.txt`.
- Dodat `ROADMAP.md` sa planom za prijavu u Safari-ju, Chrome-u i Brave-u.

## v1.0.2 (2026-11-29)

- Repozitorijum preimenovan iz `licna-karta-mac` u `citac-licne-karte-macos`.
- README: komanda za instalaciju koristi novu adresu. Stara adresa i dalje radi preko GitHub preusmerenja.
- Skripta nije menjana.

## v1.0.1 (2026-11-23)

- README: dodat spisak testiranih čitača i kartica.
- Potvrđeno da radi sa Realtek čitačem (USB `0bda:0165`) i Gemalto ličnom kartom. Modul čita token i oba sertifikata (Auth i Sign).
- Skripta nije menjana.

## v1.0.0 (2026-11-11)

- Prva verzija: instalacija jednom komandom u Terminalu.
- Instalira Firefox ako nedostaje i proverava njegov potpis.
- Preuzima srb-id-pkcs11 v0.6.0 za Apple Silicon ili Intel, uz proveru SHA-256 otiska.
- Dodaje modul "Licna karta" u Firefox preko sistemske politike, bez brisanja postojećih politika.
