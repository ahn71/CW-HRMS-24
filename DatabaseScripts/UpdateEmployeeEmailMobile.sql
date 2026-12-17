/* =====================================================================
   Update Employee Email + Mobile by EmpProximityNo
   Source : "E Mail ID for User Profile - Resp.pdf"
   Target : Personnel_EmpAddress.Email / MobileNo  (+ UserAccount.Email)
   Match  : Personnel_EmployeeInfo.EmpProximityNo  (leading zeros ignored)

   Data cleaning done by the script:
     - Email : spaces removed, lower-cased, '@gmail' / '@gmail.co' /
               '@gmailcom' fixed to '@gmail.com'. An email that still is
               not valid is NOT written (existing value is kept).
     - Mobile: non-digits removed, leading 88 dropped, a 10-digit number
               that starts with 1 gets a leading 0. Only a valid 11-digit
               01XXXXXXXXX number is written.
   Where two numbers were given, the first one is used.

   Run STEP 1 (preview) first, check it, then run STEP 2.
   ===================================================================== */

SET NOCOUNT ON;

IF OBJECT_ID('tempdb..#Src') IS NOT NULL DROP TABLE #Src;
CREATE TABLE #Src (ProxNo VARCHAR(20), RawEmail NVARCHAR(200), RawMobile NVARCHAR(50));

INSERT INTO #Src (ProxNo, RawEmail, RawMobile) VALUES
-- page 1
('1654','paikarigor27@gmail.com','01404857498'),
('1877','zahidulislam352@gmail.com','01600171866'),
('10012','naeemislamneel918334@gmail.com','01617891212'),
('1740','hmimranmiss@gmail.com','01787462816'),
('1477','tahasaif15259@gmail.com','01729909049'),
('1503','antorislam2057@gmail.com','01756869938'),
('1507','jshmahadi@gmail.com','01989868117'),
('1633','sirajulislamshorif42@gmail.com','01302874107'),
('2742','hafizurrahmanshahin91@gmail.com','01618375207'),
('2357','almunkar123@gmail.com','01302195395'),
('2506','abdullah.paikarighor555@gmail.com','01794895783'),
('5033','mehedihasan292299@gmail.com','01805590980'),
('10019','komol.joseph99@gmail.com','01793644229'),
('2653','armandewan.pkg@gmail.com','01700544965'),
('1702','ni3794900@gmail.com','01675750204'),
('1995','nurjahanakther019@gmail','01918710979'),
('2457','rhdada30@gmail.com','01300576724'),
('1777','nusratnupur9988@gmail.com','01706967272'),
('2389','pkg.nazmul@gmail.com','01745288880'),
('2492','shormilyakther686@gmail.com','01799221644'),
('1667','sifulislamshohag2020@gmail.com','01955817391'),
-- page 2
('2596','pa336444@gmail.com','Paikarighar'),
('1922','sultanaaleya541@gmail.com','01784684695'),
('2658','mdsagorhossain12062002@gmail.com','01709628204'),
('1626','alamintalukder.paikarighor@gmail.com','01786371641'),
('1856','tamim79075@gmail.com','01723979075'),
('1776','fbfor281@gmail.com','01343-310779'),
('1471','rajonkhan7472@gmail.com','01934986326'),
('2361','tanjimalammishika@gmail.com','01852026605'),
('1794','rockykhan1533@gmail.com','01717111695'),
('2692','souravkirtunia29@gmail.com','01610194213'),
('2534','yaa618081@gmail.com','0183070'),
('1948','arafatkhang538@gmail.com','01821205373'),
('2316','lamiyaafsana877@gmail.com','01828055004'),
('2432','shishirahmed.office@gmail.com','01644016302'),
('1984','aboktear@gmail.com','+8801968545695'),
('2588','smrityrahman772@gmail.com','01409087436'),
('2689','urmekhan1999@gmail.com','01997256928'),
('2785','prnobdatta2004@gmail.com','01869106790'),
('1895','fariyaakternabila@gmail.com','01747441381'),
('2546','Momin.paikarighor@gmail.com','01805590973'),
('1730','antorawaafi49@gmail.com','01316256165'),
-- page 3
('1725','nasimaahmed392@gmail.com','01966069125'),
('2801','yeasindip56@gmail.com','01639313150'),
('2352','siamtbb@gmail.com','01331643561'),
('2329','syedrakib998@gmail.com','01581187692'),
('2500','annikarahman477@gmail.com','01836517085'),
('2330','khanik2765@gmail.com','01629073404'),
('2563','monikaakterkeya56@gmail.com','1300025842'),
('1906','Saidulkhan01607@gmail.com','01607086084'),
('2752','faysal878785@gmail.com','01942514287'),
('2493','alexemon121@gmail.com','01858665321'),
('2798','Tasmia.paikarighor@gmail.com','01806560001'),
('2328','shawonhossain9877@gmail.com','01783001591'),
('2631','Piyalbd2006@gmail.com','01605330445'),
('2757','sohelahmedshamim@gmail.com','01609312042'),
('2630','arif399988@gmail.com','01787573503'),
('20007','shahadat.paikarighor@gmail.com','01843939349'),
('2388','nahidgazy020@gmail.com','01742051779'),
('2628','lizasarkar157@gmail.com','01874606523'),
('2805','sahariarajin92@gmail','01811870833'),
('10018','sabbirforwork@gmail.com','01799665506'),
('2760','mdsaimkhondhaker@gmail.com','01326889098'),
-- page 4
('2300','wdkamrulhasan@gmail.com','01733300000'),
('2807','Taslimaakterbristy965@gmail.com','01620668340'),
('10014','fouad.zamil@paikarighor.com','01805590968'),
('10016','faruk.paikarighor@gmail.com','+8801805590967'),
('10013','mushfiqurr.rahman55@gmail.com','8801745553327'),
('2717','rahmankhan.rahim@gmail.com','01841601594'),
('2809','a.shawlader208@gmail.com','01733643675'),
('2799','faria.paikarighor @gmail.com','01975660800'),
('2768','nahidhasan521848@gmail.com','01728291780'),
('1818','mushfiqurpaikarighor1818@gmail.com','01345856307'),
('2625','ahmedranaprince@gmail.com','01780427093'),
('1356','abdullahpaikarighor52@gmail.com','01816373948'),
('2759','fahmidul.official.org@gmail.com','01902211505'),
('2808','rahmanraskin123@gmail.com','01600834630'),
('2795','shifaalam871@gmail.com','01632016026'),
('1937','chayanahmedakash2525@gmail.com','01926212525'),
('1418','amirasiatic9578@gmail.com','01935680563'),
('1577','afrantawheed@gmail.com','01867146319'),
('1927','mdnadimulhaque2003@gmail.com','01310302982'),
('1589','Paikarighor123@gmail.com','01790882800'),
('1331','ismailhossainpaikarighor@gmail.com','01897669461'),
-- page 5
('2495','ahsanhabib3124@gmail.com','01902997840'),
('1603','tanjirahmd609@gmail.com','01647601112'),
('5019','dhshahin26@gmail.com','01316427962'),
('5028','nubsagar@gmail.com','01897662137'),
('5026','Rajib42273@gmail','01931506144'),
('2333','estuarymohona73@gmail.com','01622624989'),
('5029','naimul.pkg@gmail.com','01670209411'),
('2745','raihansobhan89@gmail.com','01790082800'),
('2738','mdshohardo08@gmail.com','01300449542'),
('2741','rishadmaruf6@gmail.com','01518999854'),
('5003','jenareushmrongmrong@gmail.com','01315653209'),
('2743','simom.khan.official@gmail.com','01615481121'),
('2754','ralputro.359@gmail.com','01855510538'),
('2621','sourav017810@gmail.com','01751733703'),
('5007','rabbi.ahmedx.994@gmail.com','01568297762'),
('1670','borshaahmed63@gmail.com','01730218496'),
('2744','mamummdabdullahal302@gmail.com','01315160690'),
('2739','itzmehedidear@gmail.com','01522102272'),
('2431','socchabristi@gmail.com','01343919552'),
('2626','ratishaakter21@gmail.com','01707128136'),
('2617','wk775345@gmail.com','01338433268'),
-- page 6
('2761','hrreazulislamhridoy@gmail.com','01608025649'),
('1512','sharifulislamshiyam@gmail.com','01947911055'),
('1830','durjoykumar1610@gmail.com','01612057911'),
('2556','sajidakhathunkeya205@gmail.com','01639859969'),
('2435','rozirahman780@gmail.com','01784514870'),
('1952','mdmahafuj4262@gmail.com','01316616006'),
('2824','shakibrana52@gmail.com','01880028316'),
('2502','amohiuddin028@gmail.com','01804768795'),
('1878','nymebenarif@gmail.com','01305187282'),
('10011','emran.paikarighor@gmail.com','01806903975'),
('2753','abdullaalmamun412392@gmail.com','01879329981'),
('2519','tainnahmed@gmail.com','01777526890'),
('1824','shahidahossain1997@gmail.com','01617916262'),
('2782','sshshuvot@gmail.com','01303032864'),
('1629','mstsabinaakter035@gmail.com','01989777414'),
('2616','www.ihjuborajj999@gmail.com','01640469487'),
('2430','shakib.cst@gmail.com','01746760921'),
('1759','nahidhossanpaikarighor@gmail.com','01709137613'),
('2423','sabbirhossainsagor111@gmail.com','01918148011'),
('2721','armanhossainp567@gmail.com','01866063158'),
('2783','siddikursakib@gmail.com','01533966862'),
-- page 7
('1683','yasinmohammad281@gmail.com','01314908430'),
('2605','Tanvirahamedshad@gmail.com','01303525726'),
('1717','jarinluba@gmail.com','01581030031'),
('2378','abdullahalnomanrafi123@gmail','01301061101'),
('2510','neelaislam866@gmail.com','01866362609'),
('1699','rjarinhassan@gmail.com','01869790852'),
('2790','shopnaroy39@gmail.com','01730206520'),
('2494','mehedipk55@gmail.com','01621944842'),
('2422','nadia.tabassum9691@gmail.com','01644449691'),
('2704','ishanpkg999@gmail.com','01912501872'),
('2570','istiaq.ahmed099@gmail.com','01756662846'),
('2433','adibamushfika41@gmail.com','01677201392'),
('1959','kawsarahmed1711@gmail.com','01865171068'),
('5042','motaheralam3@gmail.com','01617244703'),
('2636','shuptyjr@gmail.com','01302627619'),
('1646','bashir.nirogme@gmail.com','01312279892'),
('5025','applemahmoud27@gmail.com','01729160827'),
('2518','mehedi09hasan01@gmail.com','01636147700'),
('1628','afriakhanomapi@gmail.com','01977037994'),
('2762','istiakahmedberry@gmail.com','01618198576'),
('1509','zannatulferdushmim08@gmail.com','01614134252'),
-- page 8
('1855','ak0158591@gmail.com','01805090321'),
('5023','scorpionshakil8@gmail.com','01715737563'),
('2624','hasnatjim88@gmail.com','01313183802'),
('2751','mdmafidulislam80@gmail.com','01786886628'),
('2718','ifranrodrow@gmail.com','+880 1332-890387'),
('10015','robiul.alam@paikarighor.com','01805590965'),
('2765','mr4011251@gmail.com','01614575257'),
('1526','mdasadul000999@gmail.com','01999425989'),
('2784','alaminrk55@gmail.com','01775506858'),
('2377','avoidsabbir29@gmail.com','01336511658'),
('1793','milonmiah2290@gmail.com','01875687646'),
('1821','trinasahaeden@gmail','01744142949'),
('5006','adnan.pkg5006@gmail.com','01776299427'),
('2720','naimulislamanik1971@gmail.com','01601738856'),
('5032','arnikasultanapkg@gmail.com','01827081268'),
('2825','ruhulaminrifat77@gmail.com','01411174328'),
('2424','jahid66677788@gmail.com','01933367475'),
('5010','Nimon30@gmail.com','01748302106'),
('2609','abdulkaderjilani690@gmail.com','01301502135'),
('1525','rakibulhasan.sojib85@gmail.com','01988887785'),
('10017','gaffar.khan@paikarighor.com','01805590970'),
-- page 9
('2823','nihalnafsim@gmail.com','01906800078'),
('2740','rakibhasan606070@mail.com','01713390903'),
('2332','seu.atik.info@gmail.com','01886647049'),
('2758','reehanislamdanial@gmail.com','01614987578'),
('2763','sinthiyajahan354@gmail.com','01987951741'),
('10008','shanitrahman88@gmail.com','01989385498'),
('2639','mizanrahman4473@gmail.com','01919447348'),
('2640','mdnomanislam0168@gmail.com','01989091879'),
('1566','sujonmia.pkg@gmail.com','01715485952'),
('2442','rifatislamrohan284@gmail.com','01734984961'),
('1516','mabiamim101@gmail.com','01313256710'),
('2789','hossainmaruf931350@gmail.com','01822433746'),
('5012','ibrahimsaroar07@gmail.com','01646298554'),
('5024','limon016740@gmail.com','01633731075'),
('5015','rabbikawsar600@gmail.com','01685505600'),
('2515','2515','01737370236'),
('2562','rjmukta2017@gmail.com','01766520001'),
('5022','rubelsumaiya75@gmail.com','01540585955'),
('2826','mdsazzadhossanshabuz@gmail.com','01762769834'),
('2749','mdr730750@gmail.com','01730222919'),
('1609','ontorbabu9@gmail.com','01985-393969'),
-- page 10
('2549','bibikhadijalovely@gmail.com','01748348178'),
('1676','robiulrony41@gmail.com','01648199588'),
('2787','md.omar1.faruk1@gmail.com','01921416115'),
('5047','mridulamodhu37@gmail.com','01763443702'),
('1879','momitulislam500@gmail.com','01639203608'),
('2748','rohandgi001@gmail.com','01806158085'),
('2437','pr7088008@gmail.com','01568862978'),
('2331','abirsifat2002@gmail.com','0192820200'),
('2392','emonkhan.paikarighor@gmail.com','01318672178'),
('1843','shilamon78@gmail.com','01870009041'),
('2337','sifatkhan2930@gmail.com','01894039747'),
('2550','milonahmed437@gmail.com','01302304880'),
('1358','mehedi.paikarighor@gmail.com','01786307630'),
('2712','rkmukul123@gmail.com','01967181259'),
('5050','nuruddinhasanshuvo21@gmail.com','01811009230'),
('2788','abirahmed012005@gmail.com','01913694689'),
('1765','ashiqurr493@gmail.com','01739146333'),
('1947','lenny.paikarighor@gmail.com','01805590974'),
('2597','ruwadruwaihim@gmail.com','01330658086'),
('1920','abdullahalmahamuzzim67@gmail.com','01315785664'),
('2528','todhora090@gmail.com','01620112559'),
-- page 11
('2449','zulekhaafrinsadia@gmail','01904771961'),
('2660','Nurshohel58@gmail.com','01834800402'),
('2581','itsnirob73@gmail.com','01868886302'),
('2390','hasanj005@gmail.com','01834920145'),
('1479','tanvirpranto73@gmail.com','01614798739'),
('2792','thamidhabibpaikarighor@gmail.com','01805590982'),
('2729','shourabhowlader50@gmail.com','01997175476'),
('2456','jarintasnim111.digi@gmail.com','01932765684'),
('2594','jubayergaming004@gmail.com','01757460323'),
('2732','fahim030105@gmail.com','01751531179'),
('2598','matabbormuktar31@gmail.com','01884878360'),
('1727','j.nayma2025@gmail.com','01518994673'),
('2679','fahmidabiva12@gmail','01309716435'),
('2707','reionpkg@gmail.co','01767569597'),
('2806','fahad.paikarighor2026@gmail.com','01581902722'),
('2507','tanvir@paikarighor.com','01897662139'),
('2773','sohailahmed8590@gmail.com','01873902285'),
('1431','mdsumon.paikarighor@gmail.com','01407712600'),
('1865','tanvirulislam2591@gmail.com','01707844892'),
('2681','apon23abir@gmail.com','01322394138'),
('2511','onukobita0@gmail.com','01816088713'),
-- page 12
('2764','mariaprianka@gmail.com','01724944636'),
('2542','mosfika20055@gmail.com','01617953001'),
('2355','mehedihasan213797@gmail.com','01319193797'),
('1837','meherin659@gmail.com','01646982291'),
('1456','omar@paikarighor.com','01827514148'),
('2731','oishorjosn@gmail.com','01776100898'),
('2465','omarfaruksami36@gmail.com','01830830961'),
('2822','shuvrashreechowdhury6478@gmail.com','01847111118'),
('2735','xtemtusherkhan@gmail.com','01648776547'),
('2638','p6937975@gmail.com','01410778859'),
('2659','taniabd24.netline@gmail.com','01705274417'),
('2819','hananpkg@gmail.com','01872532071'),
('1886','rakibraju869@gmail.com','01323506636'),
('1761','armouhit02345@gmail.com','01763080939'),
('1640','boishakhipaikarighorbd@gmail.com','01842688378'),
('2725','mdminhajhassan583@gmail.com','01906734488'),
('2804','mdmiransheikh74@gmail.com','01755496863'),
('2755','rahatsiddiki123@gmail','01615314059'),
('2733','newazaliador@gmail.com','01751459690'),
('5051','jakirhossain669409@gmail.com','01925283953'),
('2541','taniakhatun1456@gmail.com','01709224614'),
-- page 13
('2304','tayeburrahman555@gmail','01978247342'),
('2821','Moshinamou@gmail.com','01776625895'),
('2727','zudosiam@gmail.com','01764337566'),
('2724','rimaakrar098@gmail.com','01610026358'),
('2633','mdimtiazislam55@gmail','01978472085'),
('2700','sumaiyahowader03@gmail.com','01963909903'),
('1951','sabbirislamakonda@gmail.com','01917390197'),
('5048','siamhossenpkg@gmail.com','01609780245'),
('1775','jakyaaktar50@gmail.com','01978245951'),
('2726','aabdussattar747@gmail.com','01619676277'),
('2414','himuakter1010.aysha@gmail.com','01933254921'),
('2463','maksudamotinmeem@gmail.com','01401544879'),
('2514','Mdshakibulhasanruman@gmail.com','01902310063'),
('1671','mdnurhossan257@gmail.com','01601699878'),
('2374','rakibulislamtextile95@gmail.com','01581171599'),
('1632','mrlabib17@gmail.com','01931897671'),
('1741','mirmhamim@gmail.com','01342576727'),
('1796','nirulhasanelf@gmail.com','01332588051'),
('2750','hasnatabdullahal@gmail.com','01648913699'),
('2555','habibaanjum9799@gmail.com','01614405953'),
('5016','selvesterrozario@gmail.com','01735394343'),
-- page 14
('1686','mstmuslima447@gmail.com','01792560583'),
('1366','Simasultana7079@gmail.com','01892214931'),
('1518','isratjahan.paikarighor@gmail','01825133306'),
('5045','mdatifkhan1230@gmail.com','01990523659'),
('5009','Uzzalmia5009@gmail.com','01326885236'),
('5031','sharafmondol6@gmail.com','01709070836'),
('2716','mannamahmudur.pkg@gmail.com','01865801385'),
('5014','shaharinalon108@gmail.com','01961819937'),
('2851','al.wasee.pkg@gmail.com','01560048907'),
('10020','ahsan.saiket@paikarighor.com','01622001332'),
('2544','tanjinalabonno2001@gmail.com','01874633308'),
('2547','embeded441@gmail.com','01907654668'),
('1625','sakilhosen3656@gmail.com','01319690700'),
('2832','mahiaakterrozoni@gmail.com','01771255056'),
('2847','nafisamim2020@gmail.com','01849976750'),
('2846','alifasfi7650@gmail.com','01974441920'),
('2865','mdsumonali01@gmail.com','01683463076'),
('2848','shulikhatun0307@gmail.com','01646744629'),
('2828','sajidhossain8272@gmail.com','01329530468'),
('2472','miajee345@gmail.com','01879439164'),
('1659','Srabon9545@gmail.com','01339735875'),
-- page 15
('1429','farzanasumu75@gmail.com','01962839012'),
('1446','suraiya.pkg@gmail.com','01705169793'),
('2670','marufahmed288bd@gmail.com','01567911712'),
('2810','osamabinyousuf2001@gmail.com','01326884635'),
('2811','zohoraf569@gmail.com','01797333518'),
('2471','shazzadhossainsagor72@gmail.com','01771914849'),
('2736','mimiakter0526@gmail.com','01870827558'),
('2645','imranhossainpkg1886@gmail.com','01908607982'),
('1423','alamin44057@gmail.com','01816597209'),
('2536','sadiapkg12@gmail.com','01938145077'),
('2669','kawsar009971@gmail.com','01735 996899'),
('1624','arifuzzamanparves104@gmail.com','01707521456'),
('2793','mosaddekali018@gmail.com','01836605080'),
('1332','sumon21.paikarighor@gmail.com','01631857523'),
('2813','shamsulmanik1377@gmail.com','01785905907'),
('1601','www.marufok778@gmail.com','01687210530'),
('2706','ahadhossain.mb@gmail.com','01706483813'),
('1542','ayub@paikarighor.com','01315260685'),
('2841','dipushahadad@gmail','01817192748'),
('2469','Mrnazmulhossain2002@gmail.com','01925382760'),
('1345','noyon.paikarighor@gmail.com','01836362094'),
-- page 16
('2646','parthodrz1@gmail.com','01521115490'),
('5049','alamxirpkg@gmail.com','01779944678'),
('5046','rhamans787@gmail.com','01992225593'),
('5017','abdulbarek1473@gmail.com','01722657288'),
('5043','mh7801313gmail@.com','1874017386'),
('5020','Ai2057905@gmailcom','01686078521'),
('20003','hridoy.chemist.pkg@gmail.com','01771371396'),
('5008','akash271539@gmail.com','01352897929'),
('2840','rayhan.kazi.sales@gmail.com','01307767650'),
('20005','mimi.paikarighor@gmail.com','01914410270'),
('2814','busratzannat@gmail.com','01984127348'),
('20006','shanjeeda.paikarighor@gmail.com','01897669454'),
('2835','Ship94974@gmail','01627546331'),
('5044','parulbegum2764@gmail.com','01923797260'),
('2606','136rohanahmed@gmail.com','01862247136'),
('5038','shukibaguam@gmail.com','01937059581'),
('2838','omorxm@gmail.com','01706506756'),
('2843','rdshohanboss@gmail','01960999874'),
('2834','shahidolislamkhokan63@gmail.com','01568041863'),
('5037','jamilaakter5037@gmail.com','01925870541'),
('2473','shanrodikdder82@gmail.com','01403315992'),
-- page 17
('2644','Excel.kaosar@gmail.com','01853845321'),
('2812','wadudalam1910@gmail.com','01605869864'),
('10001','mmh.shamim@paikarighor.com','01929771707'),
('5039','nijamuddinmiyazi18@gmail.com','01402006616'),
('4012','mehjabinmishu1318@gmail.com','01617361794'),
('20008','munni.paikarighor@gmail','01897669474'),
('2833','rahatqwe334@gmail.com','01631325041'),
('20009','Officetanzim@gmail.com','01897669464'),
('20010','khadiza.paikarighor@gmail.com','01897669465'),
('2366','mehedi.link7@gmail.com','01644429245'),
('20001','debobrata@paikarighor.com','01715343404'),
('2375','jisanrahman446@gmail.com','01845801059'),
('1337','sanjidaislam.paikarighor@gmail.com','01758372105'),
('2827','rashidul.paikarighor@gmail.com','01308274327'),
('2512','ahiyatislam5@gmail.com','01971027251'),
('2719','asrafullhassan208@gmail.com','01921143006'),
('1792','sayadul303@gmail.com','01316825243'),
('1413','iqrasultana1002@gmail.com','01948813113'),
('1679','talha@paikarighor.com','01806436498'),
('2545','godino.paikarighor@gmail.com','01628364909'),
('1328','tanvir.hossain@paikarighor.com','01897669466'),
-- page 18
('2376','moftaditushi@gmail.com','01967900068'),
('1925','faisal@paikarighor.com','01806436504'),
('2313','forhad@paikarighor.com','1897662131');

/* ---------- clean the data ---------- */
IF OBJECT_ID('tempdb..#Clean') IS NOT NULL DROP TABLE #Clean;

;WITH e AS (
    SELECT ProxNo, RawEmail, RawMobile,
           LOWER(REPLACE(LTRIM(RTRIM(RawEmail)), ' ', '')) AS Em,
           -- digits only
           REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(RawMobile)),
               '+',''),'-',''),' ',''),NCHAR(8209),''),'(',''),')',''),'.','') AS Mo
    FROM #Src
), e2 AS (
    SELECT ProxNo, RawEmail, RawMobile,
           CASE WHEN Em LIKE '%@gmail'    THEN Em + '.com'
                WHEN Em LIKE '%@gmail.co' THEN Em + 'm'
                WHEN Em LIKE '%@gmailcom' THEN REPLACE(Em, '@gmailcom', '@gmail.com')
                ELSE Em END AS Em,
           CASE WHEN Mo LIKE '880%' AND LEN(Mo) = 13 THEN SUBSTRING(Mo, 3, 11)
                WHEN Mo LIKE '1%'   AND LEN(Mo) = 10 THEN '0' + Mo
                ELSE Mo END AS Mo
    FROM e
)
SELECT ProxNo, RawEmail, RawMobile,
       CASE WHEN Em LIKE '%_@_%._%' AND Em NOT LIKE '%@%@%' AND Em NOT LIKE '%@.%'
            THEN Em END AS NewEmail,
       CASE WHEN LEN(Mo) = 11 AND Mo LIKE '01%' AND Mo NOT LIKE '%[^0-9]%'
            THEN Mo END AS NewMobile
INTO #Clean
FROM e2;

/* ---------- match with employees ---------- */
IF OBJECT_ID('tempdb..#Map') IS NOT NULL DROP TABLE #Map;

SELECT c.*, ei.EmpId, ei.EmpName, ei.EmpProximityNo
INTO #Map
FROM #Clean c
LEFT JOIN Personnel_EmployeeInfo ei
       ON TRY_CONVERT(BIGINT, LTRIM(RTRIM(ei.EmpProximityNo))) = TRY_CONVERT(BIGINT, c.ProxNo);


/* =====================================================================
   STEP 1 : PREVIEW  (nothing is changed here)
   ===================================================================== */

-- 1a. Rows that will be updated
SELECT m.ProxNo, m.EmpId, m.EmpName,
       a.Email    AS OldEmail,  m.NewEmail,
       a.MobileNo AS OldMobile, m.NewMobile
FROM #Map m
LEFT JOIN Personnel_EmpAddress a ON a.EmpId = m.EmpId
WHERE m.EmpId IS NOT NULL
ORDER BY TRY_CONVERT(BIGINT, m.ProxNo);

-- 1b. Proximity numbers NOT found in Personnel_EmployeeInfo
SELECT ProxNo, RawEmail, RawMobile FROM #Map WHERE EmpId IS NULL;

-- 1c. Proximity numbers that match MORE THAN ONE EmpId (check these!)
SELECT ProxNo, COUNT(*) AS EmpCount, STRING_AGG(EmpId, ', ') AS EmpIds
FROM #Map WHERE EmpId IS NOT NULL
GROUP BY ProxNo HAVING COUNT(*) > 1;

-- 1d. Bad email / mobile in the sheet (that field will be skipped)
SELECT ProxNo, RawEmail, NewEmail, RawMobile, NewMobile
FROM #Clean WHERE NewEmail IS NULL OR NewMobile IS NULL;


/* =====================================================================
   STEP 2 : UPDATE  (run after checking the preview)
   ===================================================================== */
BEGIN TRY
    BEGIN TRAN;

    -- 2a. Update existing address rows
    UPDATE a
       SET a.Email    = COALESCE(m.NewEmail,  a.Email),
           a.MobileNo = COALESCE(m.NewMobile, a.MobileNo)
    FROM Personnel_EmpAddress a
    INNER JOIN #Map m ON m.EmpId = a.EmpId;
    PRINT 'Personnel_EmpAddress updated : ' + CAST(@@ROWCOUNT AS VARCHAR(10));

    -- 2b. Employees with no address row yet -> insert one
    INSERT INTO Personnel_EmpAddress (EmpId, Email, MobileNo)
    SELECT m.EmpId, m.NewEmail, m.NewMobile
    FROM #Map m
    WHERE m.EmpId IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM Personnel_EmpAddress a WHERE a.EmpId = m.EmpId);
    PRINT 'Personnel_EmpAddress inserted: ' + CAST(@@ROWCOUNT AS VARCHAR(10));

    -- 2c. User login profile email
    UPDATE u
       SET u.Email = m.NewEmail
    FROM UserAccount u
    INNER JOIN #Map m ON m.EmpId = u.EmpId
    WHERE m.NewEmail IS NOT NULL;
    PRINT 'UserAccount email updated    : ' + CAST(@@ROWCOUNT AS VARCHAR(10));

    COMMIT TRAN;      -- change to ROLLBACK TRAN for a dry run
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    PRINT 'ERROR: ' + ERROR_MESSAGE();
END CATCH;
