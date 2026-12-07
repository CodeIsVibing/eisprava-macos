// Generated from the Serbian Statistical Office files kd2025_struktura.xlsx and tabela-veza-kd2010-i-kd2025.xlsx
// (stat.gov.rs, Uredba o Klasifikaciji delatnosti, Sl. glasnik RS 91/2026), transliterated to Latin. Do not edit by hand.
extension ActivityCodes {
    /// Sector letter|name
    static let sectorsRaw = """
A|POLJOPRIVREDA, ŠUMARSTVO I RIBARSTVO
B|RUDARSTVO
C|PRERAĐIVAČKA INDUSTRIJA
D|SNABDEVANJE ELEKTRIČNOM ENERGIJOM, GASOM, PAROM I KLIMATIZACIJA
E|SNABDEVANJE VODOM; KANALIZACIJA, UPRAVLJANJE OTPADOM I DELATNOSTI SANACIJE
F|GRAĐEVINARSTVO
G|TRGOVINA NA VELIKO I TRGOVINA NA MALO
H|SAOBRAĆAJ I SKLADIŠTENJE
I|USLUŽNE DELATNOSTI SMEŠTAJA I ISHRANE
J|DELATNOSTI IZDAVANJA, EMITOVANJA I PROIZVODNJE I DISTRIBUCIJE SADRŽAJA
K|TELEKOMUNIKACIJE, RAČUNARSKO PROGRAMIRANJE, KONSALTING, RAČUNARSKA INFRASTRUKTURA I OSTALE INFORMACIONE USLUŽNE DELATNOSTI
L|FINANSIJSKE DELATNOSTI I DELATNOSTI OSIGURANJA
M|DELATNOSTI POSLOVANJA NEPOKRETNOSTIMA
N|STRUČNE, NAUČNE I TEHNIČKE DELATNOSTI
O|ADMINISTRATIVNE I POMOĆNE USLUŽNE DELATNOSTI
P|JAVNA UPRAVA I ODBRANA; OBAVEZNO SOCIJALNO OSIGURANJE
Q|OBRAZOVANJE
R|ZDRAVSTVENE DELATNOSTI I SOCIJALNA ZAŠTITA
S|UMETNOST, SPORT I REKREACIJA
T|OSTALE USLUŽNE DELATNOSTI
U|DELATNOSTI DOMAĆINSTAVA KAO POSLODAVACA I DELATNOSTI PROIZVODNJE NEDIFERENCIRANIH DOBARA I USLUGA OD STRANE DOMAĆINSTAVA ZA SOPSTVENE POTREBE
V|DELATNOSTI EKSTERITORIJALNIH ORGANIZACIJA I TELA
"""
    /// KD 2025 group code|sector|name
    static let groupsRaw = """
01.11|A|Gajenje žitarica (osim pirinča), mahunarki i uljarica
01.12|A|Gajenje pirinča
01.13|A|Gajenje povrća, bostana, korenastih i krtolastih biljaka
01.14|A|Gajenje šećerne trske
01.15|A|Gajenje duvana
01.16|A|Gajenje biljaka za proizvodnju vlakana
01.19|A|Gajenje ostalih jednogodišnjih i dvogodišnjih biljaka
01.21|A|Gajenje grožđa
01.22|A|Gajenje tropskog i suptropskog voća
01.23|A|Gajenje citrusa
01.24|A|Gajenje jabučastog i koštičavog voća
01.25|A|Gajenje ostalog drvenastog i žbunastog voća i orašastih plodova
01.26|A|Gajenje uljanih plodova
01.27|A|Gajenje biljaka za pripremanje napitaka
01.28|A|Gajenje začinskog, aromatičnog i lekovitog bilja
01.29|A|Gajenje ostalih višegodišnjih biljaka
01.30|A|Gajenje sadnog materijala
01.41|A|Uzgoj muznih krava
01.42|A|Uzgoj ostalih goveda i bivola
01.43|A|Uzgoj konja i ostalih kopitara
01.44|A|Uzgoj kamila i lama
01.45|A|Uzgoj ovaca i koza
01.46|A|Uzgoj svinja
01.47|A|Uzgoj živine
01.48|A|Uzgoj ostalih životinja
01.50|A|Mešovita poljoprivredna proizvodnja
01.61|A|Delatnosti podrške biljnoj proizvodnji
01.62|A|Delatnosti podrške stočarskoj proizvodnji
01.63|A|Delatnosti posle žetve i dorada semena
01.70|A|Lov, traperstvo i povezane uslužne delatnosti
02.10|A|Gajenje šuma i ostale šumarske delatnosti
02.20|A|Seča drveća
02.30|A|Sakupljanje šumskih plodova
02.40|A|Uslužne delatnosti podrške šumarstvu
03.11|A|Morski ribolov
03.12|A|Slatkovodni ribolov
03.21|A|Morska akvakultura
03.22|A|Slatkovodna akvakultura
03.30|A|Delatnosti podrške ribolovu i akvakulturi
05.10|B|Eksploatacija kamenog uglja
05.20|B|Eksploatacija lignita
06.10|B|Eksploatacija sirove nafte
06.20|B|Eksploatacija prirodnog gasa
07.10|B|Eksploatacija ruda gvožđa
07.21|B|Eksploatacija ruda urana i torijuma
07.29|B|Eksploatacija ostalih ruda obojenih metala
08.11|B|Eksploatacija ukrasnog kamena, krečnjaka, gipsa, škriljaca i ostalog kamena
08.12|B|Eksploatacija šljunka, peska, gline i kaolina
08.91|B|Eksploatacija minerala za hemikalije i đubriva
08.92|B|Eksploatacija treseta
08.93|B|Eksploatacija soli
08.99|B|Ostalo rudarstvo neklasifikovano na drugom mestu
09.10|B|Delatnosti podrške eksploataciji nafte i prirodnog gasa
09.90|B|Delatnosti podrške ostalom rudarstvu
10.11|C|Prerada i konzervisanje mesa, osim živinskog mesa
10.12|C|Prerada i konzervisanje živinskog mesa
10.13|C|Proizvodnja mesnih i živinskih proizvoda
10.20|C|Prerada i konzervisanje ribe, ljuskara i mekušaca
10.31|C|Prerada i konzervisanje krompira
10.32|C|Proizvodnja sokova od voća i povrća
10.39|C|Ostala prerada i konzervisanje voća i povrća
10.41|C|Proizvodnja ulja i masti
10.42|C|Proizvodnja margarina i sličnih jestivih masti
10.51|C|Proizvodnja mlečnih proizvoda
10.52|C|Proizvodnja sladoleda i ostalih jestivih ledenih proizvoda
10.61|C|Proizvodnja mlinskih proizvoda
10.62|C|Proizvodnja skroba i skrobnih proizvoda
10.71|C|Proizvodnja hleba, svežih peciva i kolača
10.72|C|Proizvodnja dvopeka, keksa, trajnih peciva i kolača
10.73|C|Proizvodnja testenine
10.81|C|Proizvodnja šećera
10.82|C|Proizvodnja kakaoa, čokolade i konditorskih proizvoda
10.83|C|Prerada čaja i kafe
10.84|C|Proizvodnja začina i dodataka hrani
10.85|C|Proizvodnja gotovih jela
10.86|C|Proizvodnja homogenizovanih hranljivih preparata i dijetetske hrane
10.89|C|Proizvodnja ostalih prehrambenih proizvoda neklasifikovana na drugom mestu
10.91|C|Proizvodnja gotove hrane za domaće životinje
10.92|C|Proizvodnja gotove hrane za kućne ljubimce
11.01|C|Destilacija, prečišćavanje i mešanje žestokih pića
11.02|C|Proizvodnja vina od grožđa
11.03|C|Proizvodnja vina od jabuka i ostalih fermentisanih voćnih pića
11.04|C|Proizvodnja ostalih nedestilovanih fermentisanih pića
11.05|C|Proizvodnja piva
11.06|C|Proizvodnja slada
11.07|C|Proizvodnja bezalkoholnih pića i flaširane vode
12.00|C|Proizvodnja duvanskih proizvoda
13.10|C|Priprema i predenje tekstilnih vlakana
13.20|C|Tkanje tekstila
13.30|C|Dovršavanje tekstila
13.91|C|Proizvodnja pletenih i heklanih tkanina
13.92|C|Proizvodnja tekstila za domaćinstvo i gotovih predmeta za opremanje prostorija
13.93|C|Proizvodnja tepiha i prekrivača za pod
13.94|C|Proizvodnja konopaca, užadi, kanapa i mreža
13.95|C|Proizvodnja netkanog tekstila i predmeta od netkanog tekstila
13.96|C|Proizvodnja ostalog tehničkog i industrijskog tekstila
13.99|C|Proizvodnja ostalog tekstila neklasifikovana na drugom mestu
14.10|C|Proizvodnja pletene i heklane odeće
14.21|C|Proizvodnja gornje odeće
14.22|C|Proizvodnja donjeg veša
14.23|C|Proizvodnja radne odeće
14.24|C|Proizvodnja odevnih predmeta od kože i krzna
14.29|C|Proizvodnja ostalih odevnih predmeta i pribora neklasifikovana na drugom mestu
15.11|C|Štavljenje, obrada i bojenje kože i krzna
15.12|C|Proizvodnja putnih i ručnih torbi, sedlarskih proizvoda i kaiševa od bilo kog materijala
15.20|C|Proizvodnja obuće
16.11|C|Rezanje i obrada drveta
16.12|C|Prerada i dorada drveta
16.21|C|Proizvodnja furnira i ploča od drveta
16.22|C|Proizvodnja sastavljenih parketa
16.23|C|Proizvodnja ostale građevinske stolarije i elemenata
16.24|C|Proizvodnja ambalaže od drveta
16.25|C|Proizvodnja vrata i prozora od drveta
16.26|C|Proizvodnja čvrstih goriva od biljne biomase
16.27|C|Završna obrada drvenih proizvoda
16.28|C|Proizvodnja ostalih proizvoda od drveta, plute, slame i pletarskih materijala
17.11|C|Proizvodnja vlakana celuloze
17.12|C|Proizvodnja papira i kartona
17.21|C|Proizvodnja talasastog papira, kartona i ambalaže od papira i kartona
17.22|C|Proizvodnja predmeta od papira za domaćinstvo, higijenu i toaletne potrebe
17.23|C|Proizvodnja kancelarijskih predmeta od papira
17.24|C|Proizvodnja tapeta
17.25|C|Proizvodnja ostalih predmeta od papira i kartona
18.11|C|Štampanje novina
18.12|C|Ostalo štampanje
18.13|C|Usluge pripreme za štampu i objavljivanje
18.14|C|Knjigovezačke i srodne usluge
18.20|C|Umnožavanje snimljenih zapisa
19.10|C|Proizvodnja proizvoda koksovanja
19.20|C|Proizvodnja derivata nafte i proizvoda od fosilnih goriva
20.11|C|Proizvodnja industrijskih gasova
20.12|C|Proizvodnja sredstava za pripremanje boja i pigmenata
20.13|C|Proizvodnja ostalih osnovnih neorganskih hemikalija
20.14|C|Proizvodnja ostalih osnovnih organskih hemikalija
20.15|C|Proizvodnja veštačkih đubriva i azotnih jedinjenja
20.16|C|Proizvodnja plastičnih masa u primarnim oblicima
20.17|C|Proizvodnja sintetičkog kaučuka u primarnim oblicima
20.20|C|Proizvodnja pesticida, dezinfekcionih sredstava i ostalih hemijskih proizvoda za poljoprivredu
20.30|C|Proizvodnja boja, lakova i sličnih premaza, grafičkih boja i kitova
20.41|C|Proizvodnja sredstava za pranje, čišćenje i poliranje
20.42|C|Proizvodnja sredstava za ličnu negu
20.51|C|Proizvodnja tečnih biogoriva
20.59|C|Proizvodnja ostalih hemijskih proizvoda neklasifikovana na drugom mestu
20.60|C|Proizvodnja veštačkih vlakana
21.10|C|Proizvodnja osnovnih farmaceutskih proizvoda
21.20|C|Proizvodnja farmaceutskih preparata
22.11|C|Proizvodnja, obnova i protektiranje guma za vozila
22.12|C|Proizvodnja ostalih proizvoda od gume
22.21|C|Proizvodnja ploča, listova, cevi i profila od plastike
22.22|C|Proizvodnja ambalaže od plastike
22.23|C|Proizvodnja vrata i prozora od plastike
22.24|C|Proizvodnja predmeta od plastike za građevinarstvo
22.25|C|Prerada i dorada plastičnih proizvoda
22.26|C|Proizvodnja ostalih proizvoda od plastike
23.11|C|Proizvodnja ravnog stakla
23.12|C|Oblikovanje i obrada ravnog stakla
23.13|C|Proizvodnja šupljeg stakla
23.14|C|Proizvodnja staklenih vlakana
23.15|C|Proizvodnja i obrada ostalog stakla, uključujući tehničke staklene proizvode
23.20|C|Proizvodnja vatrostalnih proizvoda
23.31|C|Proizvodnja keramičkih pločica i ploča
23.32|C|Proizvodnja cigle, crepa i građevinskih proizvoda od pečene gline
23.41|C|Proizvodnja keramičkih predmeta za domaćinstvo i ukrasnih predmeta
23.42|C|Proizvodnja sanitarnih keramičkih proizvoda
23.43|C|Proizvodnja izolatora i izolacionog pribora od keramike
23.44|C|Proizvodnja ostalih tehničkih proizvoda od keramike
23.45|C|Proizvodnja ostalih keramičkih proizvoda
23.51|C|Proizvodnja cementa
23.52|C|Proizvodnja kreča i gipsa
23.61|C|Proizvodnja proizvoda od betona za građevinarstvo
23.62|C|Proizvodnja proizvoda od gipsa za građevinarstvo
23.63|C|Proizvodnja svežeg betona
23.64|C|Proizvodnja maltera
23.65|C|Proizvodnja proizvoda od cementa s vlaknima
23.66|C|Proizvodnja ostalih predmeta od betona, cementa i gipsa
23.70|C|Sečenje, oblikovanje i obrada kamena
23.91|C|Proizvodnja brusnih proizvoda
23.99|C|Proizvodnja ostalih proizvoda od nemetalnih minerala neklasifikovana na drugom mestu
24.10|C|Proizvodnja sirovog gvožđa, čelika i ferolegura
24.20|C|Proizvodnja čeličnih cevi, šupljih profila i fitinga
24.31|C|Hladno vučenje šipki
24.32|C|Hladno valjanje uskih traka
24.33|C|Hladno oblikovanje profila
24.34|C|Hladno vučenje žice
24.41|C|Proizvodnja plemenitih metala
24.42|C|Proizvodnja aluminijuma
24.43|C|Proizvodnja olova, cinka i kalaja
24.44|C|Proizvodnja bakra
24.45|C|Proizvodnja ostalih obojenih metala
24.46|C|Proizvodnja nuklearnog goriva
24.51|C|Livenje gvožđa
24.52|C|Livenje čelika
24.53|C|Livenje lakih metala
24.54|C|Livenje ostalih obojenih metala
25.11|C|Proizvodnja metalnih konstrukcija i delova konstrukcija
25.12|C|Proizvodnja metalnih vrata i prozora
25.21|C|Proizvodnja radijatora za centralno grejanje, parnih generatora i kotlova
25.22|C|Proizvodnja ostalih metalnih cisterni, rezervoara i kontejnera
25.30|C|Proizvodnja oružja i municije
25.40|C|Kovanje i oblikovanje metala i metalurgija praha
25.51|C|Prevlačenje metala
25.52|C|Toplotna obrada metala
25.53|C|Mašinska obrada metala
25.61|C|Proizvodnja pribora za jelo i sečiva
25.62|C|Proizvodnja brava i okova
25.63|C|Proizvodnja alata
25.91|C|Proizvodnja čeličnih buradi i slične ambalaže
25.92|C|Proizvodnja ambalaže od lakih metala
25.93|C|Proizvodnja žičanih proizvoda, lanaca i opruga
25.94|C|Proizvodnja veznih elemenata i vijčanih mašinskih proizvoda
25.99|C|Proizvodnja ostalih gotovih metalnih proizvoda neklasifikovana na drugom mestu
26.11|C|Proizvodnja elektronskih elemenata
26.12|C|Proizvodnja štampanih elektronskih ploča
26.20|C|Proizvodnja računara i periferne opreme
26.30|C|Proizvodnja komunikacione opreme
26.40|C|Proizvodnja elektronskih uređaja za široku potrošnju
26.51|C|Proizvodnja mernih, istraživačkih i navigacionih instrumenata i aparata
26.52|C|Proizvodnja satova
26.60|C|Proizvodnja opreme za zračenje, elektromedicinske i elektroterapeutske opreme
26.70|C|Proizvodnja optičkih instrumenata, magnetnih i optičkih medija i fotografske opreme
27.11|C|Proizvodnja elektromotora, generatora i transformatora
27.12|C|Proizvodnja aparata za distribuciju i kontrolu električne energije
27.20|C|Proizvodnja baterija i akumulatora
27.31|C|Proizvodnja kablova od optičkih vlakana
27.32|C|Proizvodnja ostalih elektronskih i električnih provodnika i kablova
27.33|C|Proizvodnja opreme za povezivanje žica i kablova
27.40|C|Proizvodnja opreme za osvetljenje
27.51|C|Proizvodnja električnih aparata za domaćinstvo
27.52|C|Proizvodnja neelektričnih aparata za domaćinstvo
27.90|C|Proizvodnja ostale električne opreme
28.11|C|Proizvodnja motora i turbina, osim motora za letelice i motorna vozila
28.12|C|Proizvodnja hidrauličnih pogonskih uređaja
28.13|C|Proizvodnja ostalih pumpi i kompresora
28.14|C|Proizvodnja ostalih slavina i ventila
28.15|C|Proizvodnja ležajeva, zupčanika i zupčastih pogonskih elemenata
28.21|C|Proizvodnja peći, gorionika i trajne opreme za grejanje domaćinstva
28.22|C|Proizvodnja opreme za podizanje i prenošenje
28.23|C|Proizvodnja kancelarijskih mašina i opreme, osim računara i periferne opreme
28.24|C|Proizvodnja ručnih alata sa motorom
28.25|C|Proizvodnja opreme za klimatizaciju, osim za domaćinstvo
28.29|C|Proizvodnja ostalih mašina opšte namene neklasifikovana na drugom mestu
28.30|C|Proizvodnja mašina za poljoprivredu i šumarstvo
28.41|C|Proizvodnja mašina za oblikovanje metala i alatnih mašina za obradu metala
28.42|C|Proizvodnja ostalih alatnih mašina
28.91|C|Proizvodnja mašina za metalurgiju
28.92|C|Proizvodnja mašina za rudarstvo, kamenolome i građevinarstvo
28.93|C|Proizvodnja mašina za industriju hrane, pića i duvana
28.94|C|Proizvodnja mašina za industriju tekstila, odevnih predmeta i kože
28.95|C|Proizvodnja mašina za industriju papira i kartona
28.96|C|Proizvodnja mašina za izradu plastike i gume
28.97|C|Proizvodnja mašina za aditivnu proizvodnju
28.99|C|Proizvodnja mašina za ostale specijalne namene neklasifikovana na drugom mestu
29.10|C|Proizvodnja motornih vozila
29.20|C|Proizvodnja karoserija za motorna vozila; proizvodnja prikolica i poluprikolica
29.31|C|Proizvodnja električne i elektronske opreme za motorna vozila
29.32|C|Proizvodnja ostalih delova i pribora za motorna vozila
30.11|C|Izgradnja civilnih brodova i plutajućih objekata
30.12|C|Izgradnja čamaca za sport i razonodu
30.13|C|Izgradnja vojnih brodova i plovila
30.20|C|Proizvodnja lokomotiva i šinskih vozila
30.31|C|Proizvodnja civilnih vazdušnih i svemirskih letelica i srodnih mašina
30.32|C|Proizvodnja vojnih vazdušnih i svemirskih letelica i srodnih mašina
30.40|C|Proizvodnja vojnih borbenih vozila
30.91|C|Proizvodnja motocikala
30.92|C|Proizvodnja bicikala i invalidskih kolica
30.99|C|Proizvodnja ostale transportne opreme neklasifikovana na drugom mestu
31.00|C|Proizvodnja nameštaja
32.11|C|Kovanje novca
32.12|C|Proizvodnja nakita i srodnih predmeta
32.13|C|Proizvodnja imitacije nakita (bižuterije) i srodnih predmeta
32.20|C|Proizvodnja muzičkih instrumenata
32.30|C|Proizvodnja sportske opreme
32.40|C|Proizvodnja igara i igračaka
32.50|C|Proizvodnja medicinskih i stomatoloških instrumenata i materijala
32.91|C|Proizvodnja metli i četki
32.99|C|Ostala prerađivačka industrija neklasifikovana na drugom mestu
33.11|C|Popravka i održavanje gotovih metalnih proizvoda
33.12|C|Popravka i održavanje mašina
33.13|C|Popravka i održavanje elektronske i optičke opreme
33.14|C|Popravka i održavanje električne opreme
33.15|C|Popravka i održavanje civilnih brodova i čamaca
33.16|C|Popravka i održavanje civilnih vazdušnih i svemirskih letelica
33.17|C|Popravka i održavanje ostale civilne transportne opreme
33.18|C|Popravka i održavanje vojnih borbenih vozila, brodova, čamaca, vazdušnih i svemirskih letelica
33.19|C|Popravka i održavanje ostale opreme
33.20|C|Montaža industrijskih mašina i opreme
35.11|D|Proizvodnja električne energije iz neobnovljivih izvora
35.12|D|Proizvodnja električne energije iz obnovljivih izvora
35.13|D|Prenos električne energije
35.14|D|Distribucija električne energije
35.15|D|Trgovina električnom energijom
35.16|D|Skladištenje električne energije
35.21|D|Proizvodnja gasa
35.22|D|Distribucija gasovitih goriva preko gasovoda
35.23|D|Trgovina gasovitim gorivima preko gasovoda
35.24|D|Skladištenje gasa kao deo usluga mrežnog snabdevanja
35.30|D|Snabdevanje parom i klimatizacija
35.40|D|Delatnosti zastupnika i posrednika za električnu energiju i prirodni gas
36.00|E|Sakupljanje, prečišćavanje i distribucija vode
37.00|E|Uklanjanje otpadnih voda
38.11|E|Sakupljanje otpada koji nije opasan
38.12|E|Sakupljanje opasnog otpada
38.21|E|Ponovno iskorišćenje materijala
38.22|E|Iskorišćenje energije iz otpada
38.23|E|Ostalo ponovno iskorišćenje otpada
38.31|E|Spaljivanje otpada bez iskorišćenja energije
38.32|E|Odlaganje na deponije ili trajno skladištenje otpada
38.33|E|Ostalo odlaganje otpada
39.00|E|Sanacija i ostale uslužne delatnosti upravljanja otpadom
41.00|F|Izgradnja stambenih i nestambenih zgrada
42.11|F|Izgradnja puteva i autoputeva
42.12|F|Izgradnja železničkih pruga i podzemnih železnica
42.13|F|Izgradnja mostova i tunela
42.21|F|Izgradnja cevovoda
42.22|F|Izgradnja električnih i telekomunikacionih vodova
42.91|F|Izgradnja hidrotehničkih objekata
42.99|F|Izgradnja ostalih građevinskih objekata neklasifikovana na drugom mestu
43.11|F|Rušenje objekata
43.12|F|Priprema gradilišta
43.13|F|Ispitivanje terena bušenjem i sondiranjem
43.21|F|Postavljanje električnih instalacija
43.22|F|Postavljanje vodovodnih, grejnih i klimatizacionih instalacija
43.23|F|Postavljanje izolacije
43.24|F|Ostali instalacioni radovi u građevinarstvu
43.31|F|Malterisanje
43.32|F|Ugradnja stolarije
43.33|F|Postavljanje podnih i zidnih obloga
43.34|F|Bojenje i zastakljivanje
43.35|F|Ostali završni građevinski radovi
43.41|F|Delatnosti izgradnje krovova
43.42|F|Ostale specijalizovane građevinske delatnosti u izgradnji zgrada
43.50|F|Specijalizovane građevinske delatnosti u izgradnji ostalih građevina
43.60|F|Uslužne delatnosti posredovanja u pružanju specijalizovanih građevinskih usluga
43.91|F|Delatnosti zidanja opekom i kamenom
43.99|F|Ostale specijalizovane građevinske delatnosti neklasifikovane na drugom mestu
46.11|G|Posredovanje u trgovini na veliko poljoprivrednim sirovinama, živim životinjama, tekstilnim sirovinama i poluproizvodima
46.12|G|Posredovanje u trgovini na veliko gorivima, rudama, metalima i industrijskim hemikalijama
46.13|G|Posredovanje u trgovini na veliko drvnom građom i građevinskim materijalom
46.14|G|Posredovanje u trgovini na veliko mašinama, industrijskom opremom, brodovima i vazduhoplovima
46.15|G|Posredovanje u trgovini na veliko nameštajem, proizvodima za domaćinstvo i metalnom robom
46.16|G|Posredovanje u trgovini na veliko tekstilom, odećom, krznom, obućom i proizvodima od kože
46.17|G|Posredovanje u trgovini na veliko hranom, pićima i duvanom
46.18|G|Posredovanje u trgovini na veliko ostalim posebnim proizvodima
46.19|G|Posredovanje u nespecijalizovanoj trgovini na veliko
46.21|G|Trgovina na veliko žitaricama, sirovim duvanom, semenjem i hranom za životinje
46.22|G|Trgovina na veliko cvećem i sadnicama
46.23|G|Trgovina na veliko živim životinjama
46.24|G|Trgovina na veliko sirovom, nedovršenom i dovršenom kožom
46.31|G|Trgovina na veliko voćem i povrćem
46.32|G|Trgovina na veliko mesom, proizvodima od mesa, ribom i proizvodima od ribe
46.33|G|Trgovina na veliko mlečnim proizvodima, jajima i jestivim uljima i mastima
46.34|G|Trgovina na veliko pićima
46.35|G|Trgovina na veliko duvanskim proizvodima
46.36|G|Trgovina na veliko šećerom, čokoladom i slatkišima
46.37|G|Trgovina na veliko kafom, čajevima, kakaom i začinima
46.38|G|Trgovina na veliko ostalom hranom
46.39|G|Nespecijalizovana trgovina na veliko hranom, pićima i duvanom
46.41|G|Trgovina na veliko tekstilom
46.42|G|Trgovina na veliko odećom i obućom
46.43|G|Trgovina na veliko električnim aparatima za domaćinstvo
46.44|G|Trgovina na veliko porcelanom, staklenom robom i sredstvima za čišćenje
46.45|G|Trgovina na veliko parfemima i kozmetikom
46.46|G|Trgovina na veliko farmaceutskim i medicinskim proizvodima
46.47|G|Trgovina na veliko nameštajem, tepisima i opremom za osvetljenje
46.48|G|Trgovina na veliko satovima i nakitom
46.49|G|Trgovina na veliko ostalim proizvodima za domaćinstvo
46.50|G|Trgovina na veliko informaciono-komunikacionom opremom
46.61|G|Trgovina na veliko poljoprivrednim mašinama, opremom i priborom
46.62|G|Trgovina na veliko alatnim mašinama
46.63|G|Trgovina na veliko rudarskim i građevinskim mašinama
46.64|G|Trgovina na veliko ostalim mašinama i opremom
46.71|G|Trgovina na veliko motornim vozilima
46.72|G|Trgovina na veliko delovima i priborom za motorna vozila
46.73|G|Trgovina na veliko motociklima i delovima i priborom za motocikle
46.81|G|Trgovina na veliko čvrstim, tečnim i gasovitim gorivima i srodnim proizvodima
46.82|G|Trgovina na veliko metalima i metalnim rudama
46.83|G|Trgovina na veliko drvetom, građevinskim materijalom i sanitarnom opremom
46.84|G|Trgovina na veliko metalnom robom, instalacionim materijalima, opremom i priborom za vodovod i grejanje
46.85|G|Trgovina na veliko hemijskim proizvodima
46.86|G|Trgovina na veliko ostalim poluproizvodima
46.87|G|Trgovina na veliko otpadom i ostacima
46.89|G|Ostala specijalizovana trgovina na veliko neklasifikovana na drugom mestu
46.90|G|Nespecijalizovana trgovina na veliko
47.11|G|Nespecijalizovana trgovina na malo pretežno hranom, pićima i duvanom
47.12|G|Ostala nespecijalizovana trgovina na malo
47.21|G|Trgovina na malo voćem i povrćem
47.22|G|Trgovina na malo mesom i proizvodima od mesa
47.23|G|Trgovina na malo ribom, ljuskarima i mekušcima
47.24|G|Trgovina na malo hlebom, kolačima i slatkišima
47.25|G|Trgovina na malo pićima
47.26|G|Trgovina na malo proizvodima od duvana
47.27|G|Trgovina na malo ostalom hranom
47.30|G|Trgovina na malo motornim gorivima
47.40|G|Trgovina na malo informaciono-komunikacionom opremom
47.51|G|Trgovina na malo tekstilom
47.52|G|Trgovina na malo metalnom robom, građevinskim materijalom, bojama i staklom
47.53|G|Trgovina na malo tepisima i prostirkama za pod, zidnim i podnim oblogama
47.54|G|Trgovina na malo električnim aparatima za domaćinstvo
47.55|G|Trgovina na malo nameštajem, opremom za osvetljenje, stonim posuđem i ostalim proizvodima za domaćinstvo
47.61|G|Trgovina na malo knjigama
47.62|G|Trgovina na malo novinama, ostalim periodičnim publikacijama i kancelarijskim materijalom
47.63|G|Trgovina na malo sportskom opremom
47.64|G|Trgovina na malo igrama i igračkama
47.69|G|Trgovina na malo proizvodima za kulturu i rekreaciju neklasifikovana na drugom mestu
47.71|G|Trgovina na malo odećom
47.72|G|Trgovina na malo obućom i proizvodima od kože
47.73|G|Trgovina na malo farmaceutskim proizvodima
47.74|G|Trgovina na malo medicinskim i ortopedskim pomagalima
47.75|G|Trgovina na malo kozmetičkim i toaletnim proizvodima
47.76|G|Trgovina na malo cvećem, sadnicama, đubrivima, kućnim ljubimcima i hranom za kućne ljubimce
47.77|G|Trgovina na malo satovima i nakitom
47.78|G|Trgovina na malo ostalom novom robom
47.79|G|Trgovina na malo polovnom robom
47.81|G|Trgovina na malo motornim vozilima
47.82|G|Trgovina na malo delovima i priborom za motorna vozila
47.83|G|Trgovina na malo motociklima i delovima i priborom za motocikle
47.91|G|Uslužne delatnosti posredovanja u nespecijalizovanoj trgovini na malo
47.92|G|Uslužne delatnosti posredovanja u specijalizovanoj trgovini na malo
49.11|H|Prevoz putnika železnicom
49.12|H|Ostali železnički prevoz putnika
49.20|H|Železnički prevoz tereta
49.31|H|Redovni drumski prevoz putnika
49.32|H|Povremeni drumski prevoz putnika
49.33|H|Uslužne delatnosti prevoza putnika na zahtev vozilom sa vozačem
49.34|H|Prevoz putnika žičarama i ski-liftovima
49.39|H|Ostali kopneni prevoz putnika neklasifikovan na drugom mestu
49.41|H|Drumski prevoz tereta
49.42|H|Usluge selidbe
49.50|H|Cevovodni transport
50.10|H|Pomorski i priobalni prevoz putnika
50.20|H|Pomorski i priobalni prevoz tereta
50.30|H|Prevoz putnika unutrašnjim plovnim putevima
50.40|H|Prevoz tereta unutrašnjim plovnim putevima
51.10|H|Vazdušni prevoz putnika
51.21|H|Vazdušni prevoz tereta
51.22|H|Svemirski saobraćaj
52.10|H|Skladištenje
52.21|H|Uslužne delatnosti u kopnenom saobraćaju
52.22|H|Uslužne delatnosti u vodenom saobraćaju
52.23|H|Uslužne delatnosti u vazdušnom saobraćaju
52.24|H|Manipulacija teretom
52.25|H|Uslužne delatnosti logistike
52.26|H|Ostale delatnosti podrške saobraćaju
52.31|H|Uslužne delatnosti posredovanja u prevozu tereta
52.32|H|Uslužne delatnosti posredovanja u prevozu putnika
53.10|H|Poštanske delatnosti univerzalnog uslužnog servisa
53.20|H|Ostale poštanske i kurirske delatnosti
53.30|H|Uslužne delatnosti posredovanja u poštanskim i kurirskim delatnostima
55.10|I|Hoteli i sličan smeštaj
55.20|I|Odmarališta i slični objekti za kraći boravak
55.30|I|Kampovi i parkovi za rekreativna vozila
55.40|I|Uslužne delatnosti posredovanja u pružanju usluge smeštaja
55.90|I|Ostali smeštaj
56.11|I|Delatnosti restorana
56.12|I|Delatnosti pokretnih ugostiteljskih objekata
56.21|I|Delatnosti keteringa za razne događaje
56.22|I|Delatnosti keteringa po ugovoru i ostale usluge pripremanja i posluživanja hrane
56.30|I|Delatnosti pripremanja i posluživanja pića
56.40|I|Uslužne delatnosti posredovanja u pripremanju i posluživanju hrane i pića
58.11|J|Izdavanje knjiga
58.12|J|Izdavanje novina
58.13|J|Izdavanje časopisa i periodičnih izdanja
58.19|J|Ostale izdavačke delatnosti, osim izdavanja softvera
58.21|J|Izdavanje video-igara
58.29|J|Izdavanje ostalog softvera
59.11|J|Proizvodnja kinematografskih dela i televizijskog programa
59.12|J|Postprodukcija kinematografskih dela i televizijskog programa
59.13|J|Delatnosti distribucije filmova i videa
59.14|J|Delatnosti prikazivanja filmova
59.20|J|Delatnosti snimanja i izdavanja zvučnih zapisa i muzike
60.10|J|Delatnosti emitovanja radio programa i distribucije audio sadržaja
60.20|J|Proizvodnja i emitovanje televizijskog programa i video distribucija
60.31|J|Delatnosti novinskih agencija
60.39|J|Ostale delatnosti distribucije sadržaja
61.10|K|Kablovske, bežične i satelitske telekomunikacione delatnosti
61.20|K|Preprodaja telekomunikacija i uslužne delatnosti posredovanja u telekomunikacijama
61.90|K|Ostale telekomunikacione delatnosti
62.10|K|Delatnosti računarskog programiranja
62.20|K|Konsalting u računarstvu i upravljanje računarskom opremom
62.90|K|Ostale uslužne delatnosti informacionih tehnologija i računarstva
63.10|K|Računarska infrastruktura, obrada podataka, hosting i povezane delatnosti
63.91|K|Delatnosti portala za pretragu veba
63.92|K|Ostale informacione uslužne delatnosti
64.11|L|Centralna banka
64.19|L|Ostalo monetarno posredovanje
64.21|L|Delatnosti holding društava
64.22|L|Delatnosti protočnih finansijskih institucija
64.31|L|Delatnosti investicionih fondova tržišta novca i nenovčanog tržišta
64.32|L|Delatnosti trastova, ostavinskih i zastupničkih računa
64.91|L|Finansijski lizing
64.92|L|Ostalo odobravanje kredita
64.99|L|Ostale finansijske uslužne delatnosti, osim osiguranja i penzijskih fondova, neklasifikovane na drugom mestu
65.11|L|Životno osiguranje
65.12|L|Neživotno osiguranje
65.20|L|Reosiguranje
65.30|L|Penzijski fondovi
66.11|L|Upravljanje finansijskim tržištima
66.12|L|Brokerski poslovi s hartijama od vrednosti i berzanskom robom
66.19|L|Ostale pomoćne delatnosti u finansijskim uslugama, osim osiguranja i penzijskih fondova
66.21|L|Procenjivanje rizika i šteta
66.22|L|Delatnosti zastupnika i posrednika u osiguranju
66.29|L|Pomoćne delatnosti u osiguranju i penzijskim fondovima neklasifikovane na drugom mestu
66.30|L|Delatnosti upravljanja fondovima
68.11|M|Kupovina i prodaja vlastitih nepokretnosti
68.12|M|Razvoj projekata izgradnje
68.20|M|Iznajmljivanje i upravljanje sopstvenim ili iznajmljenim nepokretnostima
68.31|M|Delatnosti posredovanja u prometu i zakupu nepokretnosti
68.32|M|Ostale delatnosti poslovanja nepokretnostima uz naknadu
69.10|N|Pravne delatnosti
69.20|N|Računovodstvene, knjigovodstvene i revizorske delatnosti; poresko savetovanje
70.10|N|Delatnosti poslovnih sedišta
70.20|N|Poslovne i ostale menadžerske konsultantske delatnosti
71.11|N|Arhitektonske delatnosti
71.12|N|Inženjerske delatnosti i povezano tehničko savetovanje
71.20|N|Tehničko ispitivanje i analize
72.10|N|Istraživanje i eksperimentalni razvoj u prirodnim i tehničko-tehnološkim naukama
72.20|N|Istraživanje i razvoj u društvenim i humanističkim naukama
73.11|N|Delatnosti reklamnih agencija
73.12|N|Medijsko predstavljanje
73.20|N|Istraživanje tržišta i ispitivanje javnog mnjenja
73.30|N|Odnosi s javnošću i komunikacijske delatnosti
74.11|N|Delatnosti dizajna industrijskih proizvoda i modnog dizajna
74.12|N|Delatnosti grafičkog dizajna i vizuelne komunikacije
74.13|N|Delatnosti dizajna enterijera
74.14|N|Ostale specijalizovane dizajnerske delatnosti
74.20|N|Fotografske delatnosti
74.30|N|Delatnosti prevođenja i tumačenja
74.91|N|Posredovanje i marketinške uslužne delatnosti u vezi sa patentima
74.99|N|Ostale stručne, naučne i tehničke delatnosti neklasifikovane na drugom mestu
75.00|N|Veterinarske delatnosti
77.11|O|Iznajmljivanje i lizing automobila i lakih motornih vozila
77.12|O|Iznajmljivanje i lizing kamiona
77.21|O|Iznajmljivanje i lizing opreme za rekreaciju i sport
77.22|O|Iznajmljivanje i lizing ostalih predmeta za ličnu upotrebu i upotrebu u domaćinstvu
77.31|O|Iznajmljivanje i lizing poljoprivrednih mašina i opreme
77.32|O|Iznajmljivanje i lizing mašina i opreme za građevinarstvo
77.33|O|Iznajmljivanje i lizing kancelarijskih mašina, opreme i računara
77.34|O|Iznajmljivanje i lizing opreme za vodeni saobraćaj
77.35|O|Iznajmljivanje i lizing opreme za vazdušni saobraćaj
77.39|O|Iznajmljivanje i lizing ostalih mašina, opreme i materijalnih dobara neklasifikovano na drugom mestu
77.40|O|Lizing intelektualne svojine i sličnih proizvoda, osim dela zaštićenih autorskim pravima
77.51|O|Uslužne delatnosti posredovanja u iznajmljivanju i lizingu automobila, kampera i prikolica
77.52|O|Uslužne delatnosti posredovanja u iznajmljivanju i lizingu ostalih materijalnih dobara i nefinansijskih nematerijalnih sredstava
78.10|O|Delatnosti agencija za zapošljavanje
78.20|O|Delatnosti agencija za privremeno zapošljavanje i ostalo ustupanje ljudskih resursa
79.11|O|Delatnosti turističkih agencija
79.12|O|Delatnosti turoperatora
79.90|O|Ostale usluge rezervacije i povezane delatnosti
80.01|O|Delatnosti istrage i privatnog obezbeđenja
80.09|O|Bezbednosne delatnosti neklasifikovane na drugom mestu
81.10|O|Kombinovane usluge održavanja objekata
81.21|O|Opšte čišćenje zgrada
81.22|O|Ostale delatnosti čišćenja zgrada i objekata
81.23|O|Ostale delatnosti čišćenja
81.30|O|Uslužne delatnosti održavanja okoline
82.10|O|Kancelarijsko-administrativne delatnosti i delatnosti podrške
82.20|O|Delatnosti pozivnih centara
82.30|O|Organizovanje sastanaka i sajmova
82.40|O|Uslužne delatnosti posredovanja u delatnostima podrške poslovanju neklasifikovane na drugom mestu
82.91|O|Delatnosti agencija za naplatu potraživanja i kreditnih biroa
82.92|O|Delatnosti pakovanja
82.99|O|Ostale uslužne delatnosti podrške poslovanju neklasifikovane na drugom mestu
84.11|P|Delatnosti državnih organa
84.12|P|Regulisanje zdravstvene zaštite, obrazovanja, kulture i ostalih društvenih usluga
84.13|P|Regulisanje i doprinos efikasnijem poslovanju preduzeća
84.21|P|Spoljni poslovi
84.22|P|Poslovi odbrane
84.23|P|Sudske i pravosudne delatnosti
84.24|P|Obezbeđivanje javnog reda i bezbednosti
84.25|P|Delatnosti vatrogasnih jedinica
84.30|P|Obavezno socijalno osiguranje
85.10|Q|Predškolsko vaspitanje i obrazovanje
85.20|Q|Osnovno obrazovanje
85.31|Q|Srednje opšte obrazovanje
85.32|Q|Srednje stručno obrazovanje
85.33|Q|Obrazovanje posle srednjeg koje nije visoko
85.40|Q|Visoko obrazovanje
85.51|Q|Obrazovanje u oblasti sporta i rekreacije
85.52|Q|Obrazovanje u oblasti kulture
85.53|Q|Delatnosti škola za vozače
85.59|Q|Ostalo obrazovanje neklasifikovano na drugom mestu
85.61|Q|Uslužne delatnosti posredovanja u obuci i podučavanju
85.69|Q|Delatnosti podrške obrazovanju neklasifikovane na drugom mestu
86.10|R|Delatnosti bolnica
86.21|R|Delatnosti opšte medicinske prakse
86.22|R|Delatnosti specijalističke medicinske prakse
86.23|R|Delatnosti stomatološke prakse
86.91|R|Usluge dijagnostičkog snimanja i delatnosti medicinskih laboratorija
86.92|R|Prevoz pacijenata ambulantnim vozilima
86.93|R|Delatnosti psihologa i psihoterapeuta, osim lekara
86.94|R|Delatnosti medicinskih sestara i babica
86.95|R|Delatnosti fizioterapeuta
86.96|R|Delatnosti tradicionalne, komplementarne i alternativne medicine
86.97|R|Uslužne delatnosti posredovanja u medicinskim, stomatološkim i ostalim zdravstvenim uslugama
86.99|R|Ostale zdravstvene delatnosti neklasifikovane na drugom mestu
87.10|R|Delatnosti socijalne zaštite sa smeštajem i medicinskom negom
87.20|R|Delatnosti socijalne zaštite sa smeštajem za osobe sa mentalnim i intelektualnim teškoćama ili bolestima zavisnosti
87.30|R|Delatnosti socijalne zaštite sa smeštajem za starije osobe ili osobe sa invaliditetom
87.91|R|Uslužne delatnosti posredovanja u delatnostima socijalne zaštite sa smeštajem
87.99|R|Ostale delatnosti socijalne zaštite sa smeštajem neklasifikovane na drugom mestu
88.10|R|Delatnosti socijalne zaštite bez smeštaja za starije osobe ili osobe sa invaliditetom
88.91|R|Delatnosti dnevne brige o deci
88.99|R|Ostale delatnosti socijalne zaštite bez smeštaja neklasifikovane na drugom mestu
90.11|S|Delatnosti književnog stvaralaštva i muzičkog komponovanja
90.12|S|Delatnosti stvaralaštva vizuelnih umetnosti
90.13|S|Delatnosti ostalog umetničkog stvaralaštva
90.20|S|Delatnosti izvođačkih umetnosti
90.31|S|Poslovanje umetničkih objekata i lokaliteta
90.39|S|Ostale delatnosti podrške umetnosti i izvođačkim umetnostima
91.11|S|Delatnosti biblioteka
91.12|S|Delatnosti arhiva
91.21|S|Delatnosti muzeja i zbirki
91.22|S|Delatnosti istorijskih lokaliteta i spomenika kulture
91.30|S|Konzervacija, restauracija i ostale delatnosti podrške kulturnom nasleđu
91.41|S|Delatnosti botaničkih i zooloških vrtova
91.42|S|Delatnosti rezervata prirode i zaštite prirodnih vrednosti
92.00|S|Delatnosti kockanja i klađenja
93.11|S|Poslovanje sportskih objekata
93.12|S|Delatnosti sportskih klubova
93.13|S|Delatnosti fitnes centara
93.19|S|Sportske delatnosti neklasifikovane na drugom mestu
93.21|S|Delatnosti zabavnih i tematskih parkova
93.29|S|Zabavne i rekreativne delatnosti neklasifikovane na drugom mestu
94.11|T|Delatnosti poslovnih organizacija i organizacija poslodavaca
94.12|T|Delatnosti profesionalnih članskih organizacija
94.20|T|Delatnosti sindikata
94.91|T|Delatnosti verskih organizacija
94.92|T|Delatnosti političkih organizacija
94.99|T|Delatnosti ostalih članskih organizacija neklasifikovane na drugom mestu
95.10|T|Popravka i održavanje računara i komunikacione opreme
95.21|T|Popravka i održavanje električnih uređaja za široku potrošnju
95.22|T|Popravka i održavanje aparata za domaćinstvo, kućne i baštenske opreme
95.23|T|Popravka i održavanje obuće i predmeta od kože
95.24|T|Popravka i održavanje nameštaja i opreme za opremanje doma
95.25|T|Popravka i održavanje satova i nakita
95.29|T|Popravka i održavanje predmeta za ličnu upotrebu i upotrebu u domaćinstvu neklasifikovana na drugom mestu
95.31|T|Popravka i održavanje motornih vozila
95.32|T|Popravka i održavanje motocikala
95.40|T|Uslužne delatnosti posredovanja u popravkama i održavanju računara, predmeta za ličnu upotrebu i upotrebu u domaćinstvu i motornih vozila i motocikala
96.10|T|Pranje i čišćenje tekstilnih i krznenih proizvoda
96.21|T|Frizerske i berberske delatnosti
96.22|T|Delatnosti nege lepote i ostali kozmetički tretmani
96.23|T|Delatnosti spa i velnes salona, saune i parnog kupatila
96.30|T|Pogrebne i povezane delatnosti
96.40|T|Uslužne delatnosti posredovanja u ličnim uslužnim delatnostima
96.91|T|Pružanje domaćih ličnih uslužnih delatnosti
96.99|T|Ostale lične uslužne delatnosti neklasifikovane na drugom mestu
97.00|U|Delatnosti domaćinstava kao poslodavaca kućnom pomoćnom osoblju
98.10|U|Proizvodnja nediferenciranih dobara od strane domaćinstava za sopstvene potrebe
98.20|U|Proizvodnja nediferenciranih usluga od strane domaćinstava za sopstvene potrebe
99.00|V|Delatnosti eksteritorijalnih organizacija i tela
"""
    /// KD 2010 code|name|new KD 2025 codes separated by commas
    static let oldRaw = """
01.11|Gajenje žita (osim pirinča), leguminoza i uljarica|01.11
01.12|Gajenje pirinča|01.12
01.13|Gajenje povrća, bostana, korenastih i krtolastih biljaka|01.13
01.14|Gajenje šećerne trske|01.14
01.15|Gajenje duvana|01.15
01.16|Gajenje biljaka za proizvodnju vlakana|01.16
01.19|Gajenje ostalih jednogodišnjih i dvogodišnjih biljaka|01.13,01.19
01.21|Gajenje grožđa|01.21
01.22|Gajenje tropskog i suptropskog voća|01.22
01.23|Gajenje agruma|01.23
01.24|Gajenje jabučastog i koštičavog voća|01.24
01.25|Gajenje ostalog drvenastog, žbunastog i jezgrastog voća|01.25
01.26|Gajenje uljnih plodova|01.26
01.27|Gajenje biljaka za pripremanje napitaka|01.27
01.28|Gajenje začinskog, aromatičnog i lekovitog bilja|01.13,01.28
01.29|Gajenje ostalih višegodišnjih biljaka|01.29
01.30|Gajenje sadnog materijala|01.30
01.41|Uzgoj muznih krava|01.41
01.42|Uzgoj drugih goveda i bivola|01.41,01.42
01.43|Uzgoj konja i drugih kopitara|01.43
01.44|Uzgoj kamila i lama|01.44
01.45|Uzgoj ovaca i koza|01.45
01.46|Uzgoj svinja|01.46
01.47|Uzgoj živine|01.47
01.49|Uzgoj ostalih životinja|01.47,01.48
01.50|Mešovita poljoprivredna proizvodnja|01.50
01.61|Uslužne delatnosti u gajenju useva i zasada|01.61
01.62|Pomoćne delatnosti u uzgoju životinja|01.47,01.62
01.63|Aktivnosti posle žetve|01.63
01.64|Dorada semena|01.63
01.70|Lov, traperstvo i odgovarajuće uslužne delatnosti|01.70
02.10|Gajenje šuma i ostale šumarske delatnosti|02.10
02.20|Seča drveća|02.20
02.30|Sakupljanje šumskih plodova|02.30
02.40|Uslužne delatnosti u vezi sa šumarstvom|02.40
03.11|Morski ribolov|03.11,03.30
03.12|Slatkovodni ribolov|03.12,03.30
03.21|Morske akvakulture|03.21,03.30
03.22|Slatkovodne akvakulture|01.48,03.22,03.30
05.10|Eksploatacija kamenog uglja i antracita|05.10
05.20|Eksploatacija lignita i mrkog uglja|05.20
06.10|Eksploatacija sirove nafte|06.10
06.20|Eksploatacija prirodnog gasa|06.20
07.10|Eksploatacija ruda gvožđa|07.10
07.21|Eksploatacija ruda urana i torijuma|07.21
07.29|Eksploatacija ruda ostalih crnih, obojenih, plemenitih i drugih metala|07.29
08.11|Eksploatacija građevinskog i ukrasnog kamena, krečnjaka, gipsa, krede|08.11
08.12|Eksploatacija šljunka, peska, gline i kaolina|08.12
08.91|Eksploatacija minerala, proizvodnja mineralnih đubriva i hemikalija|08.91
08.92|Eksploatacija treseta|08.92
08.93|Eksploatacija natrijum-hlorida|08.93
08.99|Eksploatacija ostalih nemetaličnih ruda i minerala|08.99
09.10|Uslužne delatnosti u vezi sa istraživanjem i eksploatacijom nafte i gasa|09.10
09.90|Uslužne delatnosti u vezi sa istraživanjem i eksploatacijom ostalih ruda|09.90
10.11|Prerada i konzervisanje mesa|10.11
10.12|Prerada i konzervisanje živinskog mesa|10.12
10.13|Proizvodnja mesnih prerađevina|10.13
10.20|Prerada i konzervisanje ribe, ljuskara i mekušaca|10.20
10.31|Prerada i konzervisanje krompira|10.31
10.32|Proizvodnja sokova od voća i povrća|10.32
10.39|Ostala prerada i konzervisanje voća i povrća|10.39
10.41|Proizvodnja ulja i masti|10.41
10.42|Proizvodnja margarina i sličnih jestivih masti|10.42
10.51|Prerada mleka i proizvodnja sireva|10.51
10.52|Proizvodnja sladoleda|10.52
10.61|Proizvodnja mlinskih proizvoda|10.61
10.62|Proizvodnja skroba i skrobnih proizvoda|10.62
10.71|Proizvodnja hleba, svežeg peciva i kolača|10.71
10.72|Proizvodnja dvopeka, keksa, trajnog peciva i kolača|10.72
10.73|Proizvodnja makarona, rezanaca i sličnih proizvoda od brašna|10.73
10.81|Proizvodnja šećera|10.81
10.82|Proizvodnja kakaoa, čokolade i konditorskih proizvoda|10.82
10.83|Prerada čaja i kafe|10.83
10.84|Proizvodnja začina i drugih dodataka hrani|10.84
10.85|Proizvodnja gotovih jela|10.85
10.86|Proizvodnja homogenizovanih hranljivih preparata i dijetetske hrane|10.61,10.62,10.71,10.72,10.73,10.86
10.89|Proizvodnja ostalih prehrambenih proizvoda|10.89,11.07
10.91|Proizvodnja gotove hrane za domaće životinje|10.91
10.92|Proizvodnja gotove hrane za kućne ljubimce|10.92
11.01|Destilacija, prečišćavanje i mešanje pića|11.01
11.02|Proizvodnja vina od grožđa|11.02
11.03|Proizvodnja pića i ostalih voćnih vina|11.03
11.04|Proizvodnja ostalih nedestilovanih fermentisanih pića|11.04
11.05|Proizvodnja piva|11.05
11.06|Proizvodnja slada|11.06
11.07|Proizvodnja osvežavajućih pića, mineralne vode i ostale flaširane vode|11.07
12.00|Proizvodnja duvanskih proizvoda|12.00
13.10|Priprema i predenje tekstilnih vlakana|13.10
13.20|Proizvodnja tkanina|13.20,13.96,23.99
13.30|Dovršavanje tekstila|13.30
13.91|Proizvodnja pletenih i kukičanih materijala|13.91
13.92|Proizvodnja gotovih tekstilnih proizvoda, osim odeće|13.92,13.96
13.93|Proizvodnja tepiha i prekrivača za pod|13.93
13.94|Proizvodnja užadi, kanapa, pletenica i mreža|13.94
13.95|Proizvodnja netkanog tekstila i predmeta od njega, osim odeće|13.95
13.96|Proizvodnja ostalog tehničkog i industrijskog tekstila|13.96
13.99|Proizvodnja ostalih tekstilnih predmeta|13.99
14.11|Proizvodnja kožne odeće|14.24
14.12|Proizvodnja radne odeće|14.23
14.13|Proizvodnja ostale odeće|14.10,14.21
14.14|Proizvodnja rublja|14.10,14.21,14.22
14.19|Proizvodnja ostalih odevnih predmeta i pribora|14.10,14.21,14.22,14.29
14.20|Proizvodnja proizvoda od krzna|14.24
14.31|Proizvodnja pletenih i kukičanih čarapa|14.10
14.39|Proizvodnja ostale pletene i kukičane odeće|14.10
15.11|Štavljenje i dorada kože; dorada i bojenje krzna|15.11
15.12|Proizvodnja putnih i ručnih torbi i sl., saračkih proizvoda i kaiševa|15.12
15.20|Proizvodnja obuće|15.20
16.10|Rezanje i obrada drveta|16.11,16.12
16.21|Proizvodnja furnira i ploča od drveta|16.21,16.27
16.22|Proizvodnja parketa|16.22,16.27
16.23|Proizvodnja ostale građevinske stolarije i elemenata|16.23,16.25,16.27
16.24|Proizvodnja drvne ambalaže|16.24,16.27
16.29|Proizvodnja ostalih proizvoda od drveta, plute, slame i pruća|15.20,16.26,16.27,16.28
17.11|Proizvodnja vlakana celuloze|17.11
17.12|Proizvodnja papira i kartona|17.12
17.21|Proizvodnja talasastog papira i kartona i ambalaže od papira i kartona|17.21
17.22|Proizvodnja predmeta od papira za ličnu upotrebu i upotrebu u domaćinstvu|17.22
17.23|Proizvodnja kancelarijskih predmeta od papira|17.23
17.24|Proizvodnja tapeta|17.24
17.29|Proizvodnja ostalih proizvoda od papira i kartona|17.25
18.11|Štampanje novina|18.11
18.12|Ostalo štampanje|13.30,18.12
18.13|Usluge pripreme za štampu|18.13
18.14|Knjigovezačke i srodne usluge|18.14
18.20|Umnožavanje snimljenih zapisa|18.20
19.10|Proizvodnja produkata koksovanja|19.10
19.20|Proizvodnja derivata nafte|19.20
20.11|Proizvodnja industrijskih gasova|20.11,20.14
20.12|Proizvodnja sredstava za pripremanje boja i pigmenata|20.12
20.13|Proizvodnja ostalih osnovnih neorganskih hemikalija|20.13
20.14|Proizvodnja ostalih osnovnih organskih hemikalija|20.14,20.51
20.15|Proizvodnja veštačkih đubriva i azotnih jedinjenja|20.15
20.16|Proizvodnja plastičnih masa u primarnim oblicima|20.16
20.17|Proizvodnja sintetičkog kaučuka u primarnim oblicima|20.17
20.20|Proizvodnja pesticida i hemikalija za poljoprivredu|20.20
20.30|Proizvodnja boja, lakova i sličnih premaza, grafičkih boja i kitova|20.30
20.41|Proizvodnja deterdženata, sapuna sredstava za čišćenje i poliranje|20.41
20.42|Proizvodnja parfema i toaletnih preparata|20.42
20.51|Proizvodnja eksploziva|20.59
20.52|Proizvodnja sredstava za lepljenje|20.59
20.53|Proizvodnja eteričnih ulja|20.59
20.59|Proizvodnja ostalih hemijskih proizvoda|20.51,20.59
20.60|Proizvodnja veštačkih vlakana|20.60
21.10|Proizvodnja osnovnih farmaceutskih proizvoda|21.10
21.20|Proizvodnja farmaceutskih preparata|21.20
22.11|Proizvodnja guma za vozila, protektiranje guma za vozila|22.11
22.19|Proizvodnja ostalih proizvoda od gume|15.20,22.12
22.21|Proizvodnja ploča, listova, cevi i profila od plastike|22.21,22.25
22.22|Proizvodnja ambalaže od plastike|22.22,22.25
22.23|Proizvodnja predmeta od plastike za građevinarstvo|22.23,22.24,22.25,23.66
22.29|Proizvodnja ostalih proizvoda od plastike|15.20,22.21,22.25,22.26
23.11|Proizvodnja ravnog stakla|23.11
23.12|Oblikovanje i obrada ravnog stakla|23.12,29.32
23.13|Proizvodnja šupljeg stakla|23.13
23.14|Proizvodnja staklenih vlakana|23.14
23.19|Proizvodnja i obrada ostalog stakla, uključujući tehničke staklene proizvode|23.15
23.20|Proizvodnja vatrostalnih proizvoda|23.20
23.31|Proizvodnja keramičkih pločica i ploča|23.31
23.32|Proizvodnja opeke, crepa i građevinskih proizvoda od pečene gline|23.32
23.41|Proizvodnja keramičkih predmeta za domaćinstvo i ukrasnih predmeta|23.41
23.42|Proizvodnja sanitarnih keramičkih proizvoda|23.42,31.00
23.43|Proizvodnja izolatora i izolacionog pribora od keramike|23.43
23.44|Proizvodnja ostalih tehničkih proizvoda od keramike|23.44
23.49|Proizvodnja ostalih keramičkih proizvoda|23.45
23.51|Proizvodnja cementa|23.51
23.52|Proizvodnja kreča i gipsa|23.52
23.61|Proizvodnja proizvoda od betona namenjenih za građevinarstvo|23.61
23.62|Proizvodnja proizvoda od gipsa namenjenih za građevinarstvo|23.62
23.63|Proizvodnja svežeg betona|23.63
23.64|Proizvodnja maltera|23.64
23.65|Proizvodnja proizvoda od cementa s vlaknima|23.65
23.69|Proizvodnja ostalih proizvoda od betona, gipsa i cementa|23.66
23.70|Sečenje, oblikovanje i obrada kamena|23.70
23.91|Proizvodnja brusnih proizvoda|23.91
23.99|Proizvodnja ostalih proizvoda od nemetalnih minerala|23.99
24.10|Proizvodnja sirovog gvožđa, čelika i ferolegura|24.10
24.20|Proizvodnja čeličnih cevi, šupljih profila i fitinga|24.20
24.31|Hladno valjanje šipki|24.31
24.32|Hladno valjanje pljosnatih proizvoda|24.32
24.33|Hladno oblikovanje profila|24.33
24.34|Hladno vučenje žice|24.34
24.41|Proizvodnja plemenitih metala|24.41
24.42|Proizvodnja aluminijuma|24.42
24.43|Proizvodnja olova, cinka i kalaja|24.43
24.44|Proizvodnja bakra|24.44
24.45|Proizvodnja ostalih obojenih metala|24.45
24.46|Proizvodnja nuklearnog goriva|24.46
24.51|Livenje gvožđa|24.51
24.52|Livenje čelika|24.52
24.53|Livenje lakih metala|24.53,24.54
24.54|Livenje ostalih obojenih metala|24.54
25.11|Proizvodnja metalnih konstrukcija i delova konstrukcija|25.11
25.12|Proizvodnja metalnih vrata i prozora|25.12
25.21|Proizvodnja kotlova i radijatora za centralno grejanje|25.21,28.21
25.29|Proizvodnja ostalih metalnih cisterni, rezervoara i kontejnera|25.22
25.30|Proizvodnja parnih kotlova, osim kotlova za centralno grejanje|25.21
25.40|Proizvodnja oružja i municije|25.30
25.50|Kovanje, presovanje, štancovanje i valjanje metala; metalurgija praha|25.40
25.61|Obrada i prevlačenje metala|25.51,25.52,25.53
25.62|Mašinska obrada metala|25.53
25.71|Proizvodnja sečiva|25.61
25.72|Proizvodnja brava i okova|25.62
25.73|Proizvodnja alata|25.63
25.91|Proizvodnja čeličnih buradi i slične ambalaže|25.91
25.92|Proizvodnja ambalaže od lakih metala|25.92
25.93|Proizvodnja žičanih proizvoda, lanaca i opruga|25.93
25.94|Proizvodnja veznih elemenata i vijčanih mašinskih proizvoda|25.94
25.99|Proizvodnja ostalih metalnih proizvoda|25.99
26.11|Proizvodnja elektronskih elemenata|26.11
26.12|Proizvodnja štampanih elektronskih ploča|26.12
26.20|Proizvodnja računara i periferne opreme|26.20,26.40
26.30|Proizvodnja komunikacione opreme|26.30,26.51
26.40|Proizvodnja elektronskih uređaja za široku potrošnju|26.40
26.51|Proizvodnja mernih, istraživačkih i navigacionih instrumenata i aparata|26.51
26.52|Proizvodnja satova|26.52
26.60|Proizvodnja opreme za zračenje, elektromedicinske i elektroterapeutske opreme|26.60
26.70|Proizvodnja optičkih instrumenata i fotografske opreme|26.70
26.80|Proizvodnja magnetnih i optičkih nosilaca zapisa|26.70
27.11|Proizvodnja elektromotora, generatora i transformatora|27.11,29.10
27.12|Proizvodnja opreme za distribuciju električne energije i opreme za upravljanje električnom energijom|27.11,27.12
27.20|Proizvodnja baterija i akumulatora|27.20
27.31|Proizvodnja kablova od optičkih vlakana|27.31
27.32|Proizvodnja ostalih elektronskih i električnih provodnika i kablova|27.32
27.33|Proizvodnja opreme za povezivanje žica i kablova|27.33
27.40|Proizvodnja opreme za osvetljenje|27.40
27.51|Proizvodnja električnih aparata za domaćinstvo|27.51
27.52|Proizvodnja neelektričnih aparata za domaćinstvo|27.52
27.90|Proizvodnja ostale električne opreme|27.11,27.90,29.31,32.99
28.11|Proizvodnja motora i turbina, osim za letelice i motorna vozila|28.11,29.32,30.91
28.12|Proizvodnja hidrauličnih pogonskih uređaja|28.12
28.13|Proizvodnja ostalih pumpi i kompresora|28.13
28.14|Proizvodnja ostalih slavina i ventila|28.14
28.15|Proizvodnja ležajeva, zupčanika i zupčastih pogonskih elemenata|28.15
28.21|Proizvodnja industrijskih peći i gorionika|28.21,28.25
28.22|Proizvodnja opreme za podizanje i prenošenje|28.22
28.23|Proizvodnja kancelarijskih mašina i opreme, osim računara i računarske opreme|26.20,28.23
28.24|Proizvodnja ručnih pogonskih aparata sa mehanizmima|28.24
28.25|Proizvodnja rashladne i ventilacione opreme, osim za domaćinstvo|28.25,29.32
28.29|Proizvodnja ostalih mašina i aparata opšte namene|28.29,28.93
28.30|Proizvodnja mašina za poljoprivredu i šumarstvo|28.30
28.41|Proizvodnja mašina za obradu metala|28.41
28.49|Proizvodnja ostalih alatnih mašina|27.90,28.41,28.42
28.91|Proizvodnja mašina za metalurgiju|28.91
28.92|Proizvodnja mašina za rudnike, kamenolome i građevinarstvo|28.30,28.92
28.93|Proizvodnja mašina za industriju hrane, pića i duvana|28.93
28.94|Proizvodnja mašina za industriju tekstila, odeće i kože|28.94
28.95|Proizvodnja mašina za industriju papira i kartona|28.95
28.96|Proizvodnja mašina za izradu plastike i gume|28.96,28.97
28.99|Proizvodnja mašina za ostale specijalne namene|28.97,28.99
29.10|Proizvodnja motornih vozila|29.10
29.20|Proizvodnja karoserija za motorna vozila, prikolice i poluprikolice|29.20
29.31|Proizvodnja električne i elektronske opreme za motorna vozila|29.31
29.32|Proizvodnja ostalih delova i dodatne opreme za motorna vozila|29.32
30.11|Izgradnja brodova i plovnih objekata|30.11,30.13
30.12|Izrada čamaca za sport i razonodu|30.12
30.20|Proizvodnja lokomotiva i šinskih vozila|30.20
30.30|Proizvodnja vazdušnih i svemirskih letelica i odgovarajuće opreme|30.31,30.32
30.40|Proizvodnja borbenih vojnih vozila|30.40,33.18
30.91|Proizvodnja motocikala|30.91,30.92
30.92|Proizvodnja bicikala i invalidskih kolica|30.92
30.99|Proizvodnja ostale transportne opreme|30.99
31.01|Proizvodnja nameštaja za poslovne i prodajne prostore|31.00
31.02|Proizvodnja kuhinjskog nameštaja|31.00
31.03|Proizvodnja madraca|31.00
31.09|Proizvodnja ostalog nameštaja|31.00
32.11|Kovanje novca|32.11
32.12|Proizvodnja nakita i srodnih predmeta|32.12
32.13|Proizvodnja imitacije nakita i srodnih proizvoda|32.13
32.20|Proizvodnja muzičkih instrumenata|32.20
32.30|Proizvodnja sportske opreme|32.30,32.99
32.40|Proizvodnja igara i igračaka|32.40
32.50|Proizvodnja medicinskih i stomatoloških instrumenata i materijala|26.60,32.50
32.91|Proizvodnja metli i četki|32.91
32.99|Proizvodnja ostalih predmeta|32.50,32.99
33.11|Popravka metalnih proizvoda|03.30,33.11,33.17
33.12|Popravka mašina|33.12,33.15,33.18
33.13|Popravka elektronske i optičke opreme|33.13
33.14|Popravka električne opreme|33.14
33.15|Popravka i održavanje brodova i čamaca|33.15,33.18
33.16|Popravka i održavanje letelica i svemirskih letelica|33.16,33.18
33.17|Popravka i održavanje druge transportne opreme|33.17
33.19|Popravka ostale opreme|33.19,91.30
33.20|Montaža industrijskih mašina i opreme|33.20
35.11|Proizvodnja električne energije|35.11,35.12,35.16
35.12|Prenos električne energije|35.13
35.13|Distribucija električne energije|35.14
35.14|Trgovina električnom energijom|35.15,35.40
35.21|Proizvodnja gasa|35.21
35.22|Distribucija gasovitih goriva gasovodom|35.22
35.23|Trgovina gasovitim gorivima preko gasovodne mreže|35.23,35.40
35.30|Snabdevanje parom i klimatizacija|35.30
36.00|Skupljanje, prečišćavanje i distribucija vode|36.00
37.00|Uklanjanje otpadnih voda|37.00
38.11|Skupljanje otpada koji nije opasan|38.11
38.12|Skupljanje opasnog otpada|38.12
38.21|Tretman i odlaganje otpada koji nije opasan|38.21,38.22,38.23,38.31,38.32,38.33
38.22|Tretman i odlaganje opasnog otpada|38.22,38.23,38.31,38.32,38.33
38.31|Demontaža olupina|38.21
38.32|Ponovna upotreba razvrstanih materijala|20.16,38.21
39.00|Sanacija, rekultivacija i druge usluge u oblasti upravljanja otpadom|39.00
41.10|Razrada građevinskih projekata|68.12
41.20|Izgradnja stambenih i nestambenih zgrada|41.00,43.99,91.30
42.11|Izgradnja puteva i autoputeva|42.11,43.50
42.12|Izgradnja železničkih pruga i podzemnih železnica|42.12
42.13|Izgradnja mostova i tunela|42.13
42.21|Izgradnja cevovoda|42.21
42.22|Izgradnja električnih i telekomunikacionih vodova|42.22
42.91|Izgradnja hidrotehničkih objekata|42.91
42.99|Izgradnja ostalih nepomenutih građevina|42.99,68.12
43.11|Rušenje objekata|43.11
43.12|Pripremna gradilišta|43.12
43.13|Ispitivanje terena bušenjem i sondiranjem|43.13
43.21|Postavljanje električnih instalacija|43.21
43.22|Postavljanje vodovodnih, kanalizacionih, grejnih i klimatizacionih sistema|43.22
43.29|Ostali instalacioni radovi u građevinarstvu|43.23,43.24
43.31|Malterisanje|43.31
43.32|Ugradnja stolarije|43.32
43.33|Postavljanje podnih i zidnih obloga|43.33
43.34|Bojenje i zastakljivanje|43.34
43.39|Ostali završni radovi|43.23,43.31,43.32,43.33,43.34,43.35,81.22
43.91|Krovni radovi|43.41
43.99|Ostali nepomenuti specifični građevinski radovi|42.99,43.22,43.23,43.35,43.41,43.42,43.50,43.91,43.99,81.22
45.11|Trgovina automobilima i lakim motornim vozilima|46.18,46.71,47.81,47.92
45.19|Trgovina ostalim motornim vozilima|46.18,46.71,47.81,47.92
45.20|Održavanje i popravka motornih vozila|95.31
45.31|Trgovina na veliko delovima i opremom za motorna vozila|46.18,46.72
45.32|Trgovina na malo delovima i opremom za motorna vozila|47.82,47.92
45.40|Trgovina motociklima, delovima i priborom, održavanje i popravka motocikala|46.18,46.73,47.83,47.92,95.32
46.11|Posredovanje u prodaji poljoprivrednih sirovina, životinja, tekstilnih sirovina i poluproizvoda|46.11
46.12|Posredovanje u prodaji goriva, ruda, metala i industrijskih hemikalija|46.12
46.13|Posredovanje u prodaji drvne građe i građevinskog materijala|46.13
46.14|Posredovanje u prodaji mašina, industrijske opreme, brodova i aviona|46.14
46.15|Posredovanje u prodaji nameštaja, predmeta za domaćinstvo i metalne robe|46.15
46.16|Posredovanje u prodaji tekstila, odeće, krzna, obuće i predmeta od kože|46.16
46.17|Posredovanje u prodaji hrane, pića i duvana|46.17
46.18|Specijalizovano posredovanje u prodaji posebnih proizvoda|46.18
46.19|Posredovanje u prodaji raznovrsnih proizvoda|46.19
46.21|Trgovina na veliko žitom, sirovim duvanom, semenjem i hranom za životinje|46.21
46.22|Trgovina na veliko cvećem i sadnicama|46.22
46.23|Trgovina na veliko životinjama|46.23
46.24|Trgovina na veliko sirovom, nedovršenom i dovršenom kožom|46.24
46.31|Trgovina na veliko voćem i povrćem|46.31
46.32|Trgovina na veliko mesom i proizvodima od mesa|46.32
46.33|Trgovina na veliko mlečnim proizvodima, jajima i jestivim uljima i mastima|46.33
46.34|Trgovina na veliko pićima|46.34
46.35|Trgovina na veliko duvanskim proizvodima|46.35
46.36|Trgovina na veliko šećerom, čokoladom i slatkišima|46.36
46.37|Trgovina na veliko kafom, čajevima, kakaom i začinima|46.37
46.38|Trgovina na veliko ostalom hranom, uključujući ribu, ljuskare i mekušce|46.32,46.38
46.39|Nespecijalizovana trgovina na veliko hranom, pićima i duvanom|46.39
46.41|Trgovina na veliko tekstilom|46.41
46.42|Trgovina na veliko odećom i obućom|46.42
46.43|Trgovina na veliko električnim aparatima za domaćinstvo|46.43,46.49,46.64
46.44|Trgovina na veliko porculanom, staklenom robom i sredstvima za čišćenje|46.44
46.45|Trgovina na veliko parfimerijskim i kozmetičkim proizvodima|46.45
46.46|Trgovina na veliko farmaceutskim proizvodima|46.46
46.47|Trgovina na veliko nameštajem, tepisima i opremom za osvetljenje|46.47
46.48|Trgovina na veliko satovima i nakitom|46.48
46.49|Trgovina na veliko ostalim proizvodima za domaćinstvo|46.49
46.51|Trgovina na veliko računarima, računarskom opremom i softverima|46.50
46.52|Trgovina na veliko elektronskim i telekomunikacionim delovima i opremom|46.50
46.61|Trgovina na veliko poljoprivrednim mašinama, opremom i priborom|46.61
46.62|Trgovina na veliko alatnim mašinama|46.62
46.63|Trgovina na veliko rudarskim i građevinskim mašinama|46.63
46.64|Trgovina na veliko mašinama za tekstilnu industriju i mašinama za šivenje i pletenje|46.64
46.65|Trgovina na veliko kancelarijskim nameštajem|46.47
46.66|Trgovina na veliko ostalim kancelarijskim mašinama i opremom|46.50
46.69|Trgovina na veliko ostalim mašinama i opremom|46.64
46.71|Trgovina na veliko čvrstim, tečnim i gasovitim gorivima i sličnim proizvodima|46.81
46.72|Trgovina na veliko metalima i metalnim rudama|46.82
46.73|Trgovina na veliko drvetom, građevinskim materijalom i sanitarnom opremom|46.83
46.74|Trgovina na veliko metalnom robom, instalacionim materijalima, opremom i priborom za grejanje|46.84
46.75|Trgovina na veliko hemijskim proizvodima|46.85
46.76|Trgovina na veliko ostalim poluproizvodima|46.86
46.77|Trgovina na veliko otpacima i ostacima|46.87
46.90|Nespecijalizovana trgovina na veliko|46.90
47.11|Trgovina na malo u nespecijalizovanim prodavnicama, pretežno hranom, pićima i duvanom|47.11,47.91
47.19|Ostala trgovina na malo u nespecijalizovanim prodavnicama|47.12,47.91
47.21|Trgovina na malo voćem i povrćem u specijalizovanim prodavnicama|47.21,47.92
47.22|Trgovina na malo mesom i proizvodima od mesa u specijalizovanim prodavnicama|47.22,47.92
47.23|Trgovina na malo ribom, ljuskarima i mekušcima u specijalizovanim prodavnicama|47.23,47.92
47.24|Trgovina na malo hlebom, testeninom, kolačima i slatkišima u specijalizovanim prodavnicama|47.24,47.92
47.25|Trgovina na malo pićima u specijalizovanim prodavnicama|47.25,47.92
47.26|Trgovina na malo proizvodima od duvana u specijalizovanim prodavnicama|47.26,47.92
47.29|Ostala trgovina na malo hranom u specijalizovanim prodavnicama|47.27,47.92
47.30|Trgovina na malo motornim gorivima u specijalizovanim prodavnicama|47.30,47.92
47.41|Trgovina na malo računarima, perifernim jedinicama i softverom u specijalizovanim prodavnicama|47.40,47.92
47.42|Trgovina na malo telekomunikacionom opremom u specijalizovanim prodavnicama|47.40,47.92
47.43|Trgovina na malo audio i video opremom u specijalizovanim prodavnicama|47.40,47.92
47.51|Trgovina na malo tekstilom u specijalizovanim prodavnicama|47.51,47.92
47.52|Trgovina na malo metalnom robom, bojama i staklom u specijalizovanim prodavnicama|47.52,47.92
47.53|Trgovina na malo tepisima, zidnim i podnim oblogama u specijalizovanim prodavnicama|47.53,47.92
47.54|Trgovina na malo električnim aparatima za domaćinstvo u specijalizovanim prodavnicama|47.54,47.92
47.59|Trgovina na malo nameštajem, opremom za osvetljenje i ostalim predmetima za domaćinstvo u specijalizovanim prodavnicama|47.52,47.55,47.69,47.92
47.61|Trgovina na malo knjigama u specijalizovanim prodavnicama|47.61,47.92
47.62|Trgovina na malo novinama i kancelarijskim materijalom u specijalizovanim prodavnicama|47.62,47.92
47.63|Trgovina na malo muzičkim i video zapisima u specijalizovanim prodavnicama|47.69,47.92
47.64|Trgovina na malo sportskom opremom u specijalizovanim prodavnicama|47.63,47.92
47.65|Trgovina na malo igrama i igračkama u specijalizovanim prodavnicama|47.64,47.92
47.71|Trgovina na malo odećom u specijalizovanim prodavnicama|47.71,47.92
47.72|Trgovina na malo obućom i predmetima od kože u specijalizovanim prodavnicama|47.72,47.92
47.73|Trgovina na malo farmaceutskim proizvodima u specijalizovanim prodavnicama – apotekama|47.73,47.92
47.74|Trgovina na malo medicinskim i ortopedskim pomagalima u specijalizovanim prodavnicama|47.74,47.92
47.75|Trgovina na malo kozmetičkim i toaletnim proizvodima u specijalizovanim prodavnicama|47.75,47.92
47.76|Trgovina na malo cvećem, sadnicama, semenjem, đubrivima, kućnim ljubimcima i hranom za kućne ljubimce u specijalizovanim prodavnicama|47.76,47.92
47.77|Trgovina na malo satovima i nakitom u specijalizovanim prodavnicama|47.77,47.92
47.78|Ostala trgovina na malo novim proizvodima u specijalizovanim prodavnicama|47.55,47.63,47.69,47.74,47.78,47.92
47.79|Trgovina na malo polovnom robom u prodavnicama|47.79,47.91,47.92
47.81|Trgovina na malo hranom, pićima i duvanskim proizvodima na tezgama i pijacama|47.11,47.21,47.22,47.23,47.24,47.25,47.26,47.27
47.82|Trgovina na malo tekstilom, odećom i obućom na tezgama i pijacama|47.12,47.51,47.71,47.72,47.79
47.89|Trgovina na malo ostalom robom na tezgama i pijacama|47.12,47.40,47.52,47.53,47.54,47.55,47.61,47.62,47.63,47.64,47.69,47.74,47.75,47.76,47.77,47.78,47.79
47.91|Trgovina na malo posredstvom pošte ili preko interneta|47.11,47.12,47.21,47.22,47.23,47.24,47.25,47.26,47.27,47.40,47.51,47.52,47.53,47.54,47.55,47.61,47.62,47.63,47.64,47.69,47.71,47.72,47.73,47.74,47.75,47.76,47.77,47.78,47.79,47.91,47.92,60.39
47.99|Ostala trgovina na malo izvan prodavnica, tezgi i pijaca|47.11,47.12,47.21,47.22,47.23,47.24,47.25,47.26,47.27,47.40,47.51,47.52,47.53,47.54,47.55,47.61,47.62,47.63,47.64,47.69,47.71,47.72,47.74,47.75,47.76,47.77,47.78,47.79,47.91,47.92
49.10|Železnički prevoz putnika, daljinski i regionalni|49.11,49.12
49.20|Železnički prevoz tereta|49.20
49.31|Gradski i prigradski kopneni prevoz putnika|49.12,49.31,49.34
49.32|Taksi prevoz|49.33,52.32
49.39|Ostali prevoz putnika u kopnenom saobraćaju|49.31,49.32,49.34,49.39
49.41|Drumski prevoz tereta|49.41,52.24
49.42|Usluge preseljenja|49.42
49.50|Cevovodni transport|49.50
50.10|Pomorski i priobalni prevoz putnika|50.10
50.20|Pomorski i priobalni prevoz tereta|50.20
50.30|Prevoz putnika unutrašnjim plovnim putevima|50.30
50.40|Prevoz tereta unutrašnjim plovnim putevima|50.40
51.10|Vazdušni prevoz putnika|51.10
51.21|Vazdušni prevoz tereta|51.21
51.22|Vasionski saobraćaj|51.22
52.10|Skladištenje|35.24,52.10,63.10
52.21|Uslužne delatnosti u kopnenom saobraćaju|52.21
52.22|Uslužne delatnosti u vodenom saobraćaju|52.22
52.23|Uslužne delatnosti u vazdušnom saobraćaju|52.23
52.24|Manipulacija teretom|52.24
52.29|Ostale prateće delatnosti u saobraćaju|52.25,52.26,52.31,52.32
53.10|Poštanske aktivnosti javnog servisa|53.10
53.20|Poštanske aktivnosti komercijalnog servisa|53.20
55.10|Hoteli i sličan smeštaj|55.10
55.20|Odmarališta i slični objekti za kraći boravak|55.20
55.30|Delatnost kampova, auto-kampova i kampova za turističke prikolice|55.30
55.90|Ostali smeštaj|55.90
56.10|Delatnosti restorana i pokretnih ugostiteljskih objekta|56.11,56.12
56.21|Ketering|56.21
56.29|Ostale usluge pripremanja i posluživanja hrane|56.22
56.30|Usluge pripremanja i posluživanja pića|56.30
58.11|Izdavanje knjiga|58.11
58.12|Izdavanje imenika i adresara|58.19
58.13|Izdavanje novina|58.12
58.14|Izdavanje časopisa i periodičnih izdanja|58.13
58.19|Ostala izdavačka delatnost|58.19
58.21|Izdavanje računarskih igara|58.21
58.29|Izdavanje ostalih softvera|58.29
59.11|Proizvodnja kinematografskih dela, audio-vizuelnih proizvoda i televizijskog programa|59.11
59.12|Delatnosti koje slede nakon faze snimanja u proizvodnji kinematografskih dela i televizijskog programa|59.12
59.13|Distribucija kinematografskih dela, audio-vizuelnih dela i televizijskog programa|59.13
59.14|Delatnost prikazivanja kinematografskih dela|59.14
59.20|Snimanje i izdavanje zvučnih zapisa i muzike|59.20
60.10|Emitovanje radio-programa|60.10
60.20|Proizvodnja i emitovanje televizijskog programa|60.20
61.10|Kablovske telekomunikacije|61.10
61.20|Bežične telekomunikacije|61.10,61.90
61.30|Satelitske telekomunikacije|61.10
61.90|Ostale telekomunikacione delatnosti|61.20,61.90
62.01|Računarsko programiranje|62.10
62.02|Konsultantske delatnosti u oblasti informacione tehnologije|62.20
62.03|Upravljanje računarskom opremom|62.20
62.09|Ostale usluge informacione tehnologije|62.90
63.11|Obrada podataka, hosting i sl.|60.20,60.39,63.10
63.12|Veb portali|60.39,63.91
63.91|Delatnosti novinskih agencija|60.31
63.99|Informacione uslužne delatnosti na drugom mestu nepomenute|63.92
64.11|Centralna banka|64.11
64.19|Ostalo monetarno posredovanje|64.19
64.20|Delatnost holding kompanija|64.21,64.22
64.30|Poverenički fondovi (trastovi), investicioni fondovi i slični finansijski entiteti|64.31,64.32
64.91|Finansijski lizing|64.91
64.92|Ostale usluge kreditiranja|64.92
64.99|Ostale nepomenute finansijske usluge, osim osiguranja i penzijskih fondova|64.22,64.92,64.99
65.11|Životno osiguranje|65.11
65.12|Neživotno osiguranje|65.12
65.20|Reosiguranje|65.20
65.30|Penzijski fondovi|65.30
66.11|Finansijske i robne berze|66.11
66.12|Brokerski poslovi s hartijama od vrednosti i berzanskom robom|66.12
66.19|Ostale pomoćne delatnosti u pružanju finansijskih usluga, osim osiguranja i penzijskih fondova|66.19,66.30
66.21|Obrada odštetnih zahteva i procenjivanje rizika i šteta|66.21
66.22|Delatnost zastupnika i posrednika u osiguranju|66.22
66.29|Ostale pomoćne delatnosti u osiguranju i penzijskim fondovima|66.29
66.30|Upravljanje fondovima|66.30
68.10|Kupovina i prodaja vlastitih nekretnina|68.11
68.20|Iznajmljivanje vlastitih ili iznajmljenih nekretnina i upravljanje njima|55.90,68.20
68.31|Delatnost agencija za nekretnine|68.31,68.32
68.32|Upravljanje nekretninama za naknadu|68.32
69.10|Pravni poslovi|69.10
69.20|Računovodstveni, knjigovodstveni i revizorski poslovi; poresko savetovanje|69.20
70.10|Upravljanje ekonomskim subjektom|70.10
70.21|Delatnost komunikacija i odnosa s javnošću|73.30
70.22|Konsultantske aktivnosti u vezi s poslovanjem i ostalim upravljanjem|70.20
71.11|Arhitektonska delatnost|71.11
71.12|Inženjerske delatnosti i tehničko savetovanje|71.12
71.20|Tehničko ispitivanje i analize|71.20
72.11|Istraživanje i eksperimentalni razvoj u biotehnologiji|72.10
72.19|Istraživanje i razvoj u ostalim prirodnim i tehničko-tehnološkim naukama|72.10
72.20|Istraživanje i razvoj u društvenim i humanističkim naukama|72.20
73.11|Delatnost reklamnih agencija|73.11
73.12|Medijsko predstavljanje|73.12
73.20|Istraživanje tržišta i ispitivanje javnog mnjenja|73.20
74.10|Specijalizovane dizajnerske delatnosti|74.11,74.12,74.13,74.14
74.20|Fotografske usluge|18.12,74.20
74.30|Prevođenje i usluge tumača|74.30
74.90|Ostale stručne, naučne i tehničke delatnosti|74.91,74.99,80.09
75.00|Veterinarska delatnost|75.00
77.11|Iznajmljivanje i lizing automobila i lakih motornih vozila|77.11
77.12|Iznajmljivanje i lizing kamiona|77.11,77.12
77.21|Iznajmljivanje i lizing opreme za rekreaciju i sport|77.21
77.22|Iznajmljivanje video-kaseta i kompakt-diskova|77.22
77.29|Iznajmljivanje i lizing ostalih predmeta za ličnu upotrebu i upotrebu u domaćinstvu|77.22
77.31|Iznajmljivanje i lizing poljoprivrednih mašina i opreme|77.31
77.32|Iznajmljivanje i lizing mašina i opreme za građevinarstvo|77.32
77.33|Iznajmljivanje i lizing kancelarijskih mašina i kancelarijske opreme (uključujući računare)|77.33
77.34|Iznajmljivanje i lizing opreme za vodeni transport|77.34
77.35|Iznajmljivanje i lizing opreme za vazdušni transport|77.35
77.39|Iznajmljivanje i lizing ostalih mašina, opreme i materijalnih dobara|77.11,77.12,77.39
77.40|Lizing intelektualne svojine i sličnih proizvoda, autorskih dela i predmeta srodnih prava|77.40
78.10|Delatnost agencija za zapošljavanje|78.10
78.20|Delatnost agencija za privremeno zapošljavanje|78.20
78.30|Ostalo ustupanje ljudskih resursa|78.20
79.11|Delatnost putničkih agencija|52.32,55.40,77.51,79.11
79.12|Delatnost tur-operatora|79.12
79.90|Ostale usluge rezervacije i delatnosti povezane s njima|52.32,55.40,56.40,77.51,79.90,82.40
80.10|Delatnost privatnog obezbeđenja|80.01
80.20|Usluge sistema obezbeđenja|80.09
80.30|Istražne delatnosti|80.01
81.10|Usluge održavanja objekata|81.10
81.21|Usluge redovnog čišćenja zgrada|81.21,96.91
81.22|Usluge ostalog čišćenja zgrada i opreme|81.22
81.29|Usluge ostalog čišćenja|81.23
81.30|Usluge uređenja i održavanja okoline|81.30
82.11|Kombinovane kancelarijsko-administrativne usluge|82.10
82.19|Fotokopiranje, pripremanje dokumenata i druga specijalizovana kancelarijska podrška|18.12,82.10
82.20|Delatnost pozivnih centara|82.20
82.30|Organizovanje sastanaka i sajmova|82.30,93.29
82.91|Delatnost agencija za naplatu potraživanja i kreditnih biroa|82.91
82.92|Usluge pakovanja|82.92
82.99|Ostale uslužne aktivnosti podrške poslovanju|43.60,46.11,46.12,46.13,46.14,46.15,46.16,46.17,46.18,46.19,47.91,47.92,53.30,61.20,77.51,77.52,82.40,82.91,82.99,85.61,86.97,87.91,95.40,96.40
84.11|Delatnost državnih organa|84.11
84.12|Uređivanje delatnosti subjekata koji pružaju zdravstvenu zaštitu, usluge u obrazovanju i kulturi i druge društvene usluge, osim obaveznog socijalnog osiguranja|84.12
84.13|Uređenje poslovanja i doprinos uspešnijem poslovanju u oblasti ekonomije|84.13
84.21|Spoljni poslovi|84.21
84.22|Poslovi odbrane|84.22
84.23|Sudske i pravosudne delatnosti|84.23
84.24|Obezbeđivanje javnog reda i bezbednosti|84.24
84.25|Delatnost vatrogasnih jedinica|84.25
84.30|Obavezno socijalno osiguranje|84.30
85.10|Predškolsko obrazovanje|85.10
85.20|Osnovno obrazovanje|85.20
85.31|Srednje opšte obrazovanje|85.31
85.32|Srednje stručno obrazovanje|85.32
85.41|Obrazovanje posle srednjeg koje nije visoko|85.33
85.42|Visoko obrazovanje|85.40
85.51|Sportsko i rekreativno obrazovanje|85.51,93.13
85.52|Umetničko obrazovanje|85.52
85.53|Delatnost škola za vozače|85.53
85.59|Ostalo obrazovanje|85.59
85.60|Pomoćne obrazovne delatnosti|85.69
86.10|Delatnost bolnica|86.10
86.21|Opšta medicinska praksa|86.21
86.22|Specijalistička medicinska praksa|86.22
86.23|Stomatološka praksa|86.23
86.90|Ostala zdravstvena zaštita|86.91,86.92,86.93,86.94,86.95,86.96,86.99
87.10|Delatnosti smeštajnih ustanova s medicinskom negom|87.10
87.20|Socijalno staranje u smeštajnim ustanovama za lica s teškoćama u razvoju, duševno obolele osobe i osobe s bolestima zavisnosti|87.20
87.30|Rad ustanova za stara lica i lica s posebnim potrebama|87.30
87.90|Ostali oblici socijalne zaštite sa smeštajem|87.99
88.10|Socijalna zaštita bez smeštaja za stara lica i lica s posebnim potrebama|88.10
88.91|Delatnost dnevne brige o deci|85.10,88.91
88.99|Ostala nepomenuta socijalna zaštita bez smeštaja|88.99
90.01|Izvođačka umetnost|90.20
90.02|Druge umetničke delatnosti u okviru izvođačke umetnosti|90.39
90.03|Umetničko stvaralaštvo|90.11,90.12,90.13,91.30
90.04|Rad umetničkih ustanova|90.31
91.01|Delatnosti biblioteka i arhiva|91.11,91.12
91.02|Delatnost muzeja galerija i zbirki|91.21
91.03|Zaštita i održavanje nepokretnih kulturnih dobara, kulturno-istorijskih lokacija, zgrada i sličnih turističkih spomenika|91.22
91.04|Delatnost botaničkih i zooloških vrtova i zaštita prirodnih vrednosti|91.41,91.42
92.00|Kockanje i klađenje|92.00
93.11|Delatnost sportskih objekata|93.11,93.12,93.29
93.12|Delatnost sportskih klubova|93.12
93.13|Delatnost fitnes klubova|93.13
93.19|Ostale sportske delatnosti|93.19,93.29
93.21|Delatnost zabavnih i tematskih parkova|93.21,93.29
93.29|Ostale zabavne i rekreativne delatnosti|84.25,93.11,93.12,93.19,93.29
94.11|Delatnosti poslovnih udruženja i udruženja poslodavaca|94.11
94.12|Delatnosti strukovnih udruženja|94.12
94.20|Delatnost sindikata|94.20
94.91|Delatnost verskih organizacija|94.91
94.92|Delatnost političkih organizacija|94.92
94.99|Delatnost ostalih organizacija na bazi učlanjenja|94.99
95.11|Popravka računara i periferne opreme|95.10
95.12|Popravka komunikacione opreme|95.10
95.21|Popravka elektronskih aparata za široku upotrebu|95.21
95.22|Popravka aparata za domaćinstvo i kućne i baštenske opreme|95.22
95.23|Popravka obuće i predmeta od kože|95.23
95.24|Održavanje i popravka nameštaja|95.24
95.25|Popravka satova i nakita|95.25
95.29|Popravka ostalih ličnih predmeta i predmeta za domaćinstvo|95.29
96.01|Pranje i hemijsko čišćenje tekstilnih i krznenih proizvoda|53.20,96.10,96.91
96.02|Delatnost frizerskih i kozmetičkih salona|96.21,96.22
96.03|Pogrebne i srodne delatnosti|96.30
96.04|Delatnost nege i održavanja tela|96.23
96.09|Ostale nepomenute lične uslužne delatnosti|96.99
97.00|Delatnost domaćinstava koja zapošljavaju poslugu|97.00
98.10|Delatnost domaćinstava koja proizvode robu za sopstvene potrebe|98.10
98.20|Delatnost domaćinstava koja obezbeđuju usluge za sopstvene potrebe|98.20
99.00|Delatnost eksteritorijalnih organizacija i tela|99.00
"""
}
