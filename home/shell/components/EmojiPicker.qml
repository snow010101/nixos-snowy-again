// components/EmojiPicker.qml
// IPC: qs ipc call emoji toggle | open | close
// Требует: wtype, wl-clipboard, шрифт Noto Color Emoji
import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root

    property var theme: ({})

    readonly property color cPrimary:   root.theme.primary   || "#a6e3a1"
    readonly property color cOnPrimary: root.theme.onPrimary || "#000000"
    readonly property color cSurface:   root.theme.surface   || "#161618"
    readonly property color cOnSurface: root.theme.onSurface || "#f5f5f7"
    readonly property color cOutline:   root.theme.outline   || "#2c2c2e"
    readonly property color cMuted:     root.theme.muted     || "#98989d"

    readonly property string uiFont: "Sans Serif"
    readonly property string emojiFont: "Noto Color Emoji"

    property bool opened: false
    visible: opened

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:emoji"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    focusable: true

    readonly property int cols: 8
    readonly property real chrome: 186                      // шапка+поиск+чипы+футер+отступы
    readonly property real cell: (440 - 28) / cols
    readonly property int rows: Math.max(1, Math.ceil(filtered.length / cols))
    readonly property real gridH: rows * cell

    readonly property var categories: [
        { id: "recent",  label: "Недавние",   icon: "🕘" },
        { id: "all",     label: "Все",        icon: "✨" },
        { id: "smileys", label: "Смайлы",     icon: "😀" },
        { id: "people",  label: "Люди",       icon: "👋" },
        { id: "animals", label: "Животные",   icon: "🐶" },
        { id: "food",    label: "Еда",        icon: "🍎" },
        { id: "activity",label: "Активность", icon: "⚽" },
        { id: "travel",  label: "Места",      icon: "🚗" },
        { id: "objects", label: "Объекты",    icon: "💡" },
        { id: "symbols", label: "Символы",    icon: "❤️" }
    ]

    readonly property var raw: ({
        smileys: [
            ["😀","grinning","улыбка радость smile"], ["😃","smiley","радость"], ["😄","smile","смех радость"],
            ["😁","grin","ухмылка"], ["😆","laughing","смех хаха"], ["😅","sweat smile","смех пот"],
            ["🤣","rofl","ржу катаюсь"], ["😂","joy","слезы смех"], ["🙂","slight smile","легкая улыбка"],
            ["😉","wink","подмигивание"], ["😊","blush","румянец приятно"], ["😇","angel","ангел святой"],
            ["🥰","love","любовь сердечки"], ["😍","heart eyes","влюблен глаза сердца"], ["🤩","star struck","звезды восторг"],
            ["😘","kiss","поцелуй"], ["😋","yum","вкусно ням"], ["😛","tongue","язык"],
            ["😜","wink tongue","язык подмиг"], ["🤪","zany","безумие"], ["🤑","money mouth","деньги рот"],
            ["🤗","hug","обнимашки"], ["🤭","hand over mouth","ой рот"], ["🤫","shush","тихо тсс"],
            ["🤔","thinking","думаю хм"], ["🤐","zipper","рот замок молчу"], ["😐","neutral","нейтрально"],
            ["😏","smirk","ухмылка"], ["🙄","roll eyes","закатил глаза"], ["😬","grimace","гримаса"],
            ["😌","relieved","облегчение"], ["😔","pensive","грусть задумчив"], ["😪","sleepy","сонный"],
            ["😴","sleeping","сплю сон"], ["😷","mask","маска больной"], ["🤒","thermometer","температура больной"],
            ["🤢","nauseated","тошнит"], ["🤮","vomit","рвота"], ["🥵","hot","жарко"],
            ["🥶","cold","холодно"], ["😵","dizzy","головокружение"], ["🤯","exploding head","взрыв мозга"],
            ["🥳","party","праздник вечеринка"], ["😎","cool","круто очки"], ["🤓","nerd","ботан очки"],
            ["😕","confused","смущен"], ["😟","worried","беспокойство"], ["😮","open mouth","ого рот"],
            ["😲","astonished","удивление"], ["😳","flushed","смущение краснею"], ["🥺","pleading","умоляю щенячьи"],
            ["😢","cry","плач слеза"], ["😭","sob","рыдаю плач"], ["😱","scream","крик ужас"],
            ["😤","triumph","злость пар"], ["😡","rage","злюсь красный"], ["🤬","cursing","мат ругаюсь"],
            ["😈","devil","дьявол"], ["💀","skull","череп смерть"], ["💩","poop","какашка"],
            ["🤡","clown","клоун"], ["👻","ghost","призрак"], ["👽","alien","пришелец"], ["🤖","robot","робот"]
        ],
        people: [
            ["👋","wave","привет пока рука"], ["🤚","raised back","рука"], ["✋","hand","стоп рука"],
            ["🖖","vulcan","вулкан спок"], ["👌","ok","ок хорошо"], ["🤌","pinched","щепотка итальянский"],
            ["✌️","peace","мир виктори"], ["🤞","crossed","удача пальцы"], ["🤟","love you","люблю жест"],
            ["🤘","rock","рок коза"], ["🤙","call me","позвони"], ["👈","left","влево"],
            ["👉","right","вправо"], ["👆","up","вверх"], ["👇","down","вниз"],
            ["👍","thumbs up","лайк класс большой палец"], ["👎","thumbs down","дизлайк плохо"],
            ["✊","fist","кулак"], ["👊","punch","удар кулак"], ["👏","clap","хлопаю аплодисменты"],
            ["🙌","raised hands","ура руки"], ["🤲","palms","ладони"], ["🤝","handshake","рукопожатие договор"],
            ["🙏","pray","спасибо молю просьба"], ["💅","nails","маникюр"], ["🤳","selfie","селфи"],
            ["💪","muscle","сила бицепс"], ["🦾","mech arm","протез рука"], ["🦵","leg","нога"],
            ["🦶","foot","ступня"], ["👂","ear","ухо"], ["👃","nose","нос"], ["🧠","brain","мозг"],
            ["👀","eyes","глаза смотрю"], ["👁️","eye","глаз"], ["👄","mouth","рот губы"], ["💋","kiss mark","поцелуй губы"]
        ],
        animals: [
            ["🐶","dog","собака пес"], ["🐱","cat","кот кошка"], ["🐭","mouse","мышь"],
            ["🐹","hamster","хомяк"], ["🐰","rabbit","кролик заяц"], ["🦊","fox","лиса"],
            ["🐻","bear","медведь"], ["🐼","panda","панда"], ["🐨","koala","коала"],
            ["🐯","tiger","тигр"], ["🦁","lion","лев"], ["🐮","cow","корова"],
            ["🐷","pig","свинья"], ["🐸","frog","лягушка"], ["🐵","monkey","обезьяна"],
            ["🙈","see no","не вижу обезьяна"], ["🙉","hear no","не слышу"], ["🙊","speak no","не скажу"],
            ["🐔","chicken","курица"], ["🐧","penguin","пингвин"], ["🐦","bird","птица"],
            ["🦆","duck","утка"], ["🦅","eagle","орел"], ["🦉","owl","сова"],
            ["🦇","bat","летучая мышь"], ["🐺","wolf","волк"], ["🐗","boar","кабан"],
            ["🐴","horse","лошадь"], ["🦄","unicorn","единорог"], ["🐝","bee","пчела"],
            ["🐛","bug","жук гусеница"], ["🦋","butterfly","бабочка"], ["🐌","snail","улитка"],
            ["🐞","ladybug","божья коровка"], ["🐜","ant","муравей"], ["🕷️","spider","паук"],
            ["🐢","turtle","черепаха"], ["🐍","snake","змея"], ["🦎","lizard","ящерица"],
            ["🦖","t-rex","динозавр тирекс"], ["🐙","octopus","осьминог"], ["🦑","squid","кальмар"],
            ["🦀","crab","краб"], ["🐡","blowfish","рыба фугу"], ["🐠","fish","рыба"],
            ["🐬","dolphin","дельфин"], ["🐳","whale","кит"], ["🦈","shark","акула"],
            ["🐊","crocodile","крокодил"], ["🦓","zebra","зебра"], ["🦍","gorilla","горилла"],
            ["🐘","elephant","слон"], ["🦒","giraffe","жираф"], ["🦘","kangaroo","кенгуру"],
            ["🐑","sheep","овца"], ["🐐","goat","коза"], ["🦌","deer","олень"],
            ["🐕","dog2","собака"], ["🐈","cat2","кот"], ["🦚","peacock","павлин"],
            ["🦜","parrot","попугай"], ["🦢","swan","лебедь"], ["🦩","flamingo","фламинго"],
            ["🕊️","dove","голубь мир"], ["🦝","raccoon","енот"], ["🦦","otter","выдра"],
            ["🦥","sloth","ленивец"], ["🐿️","chipmunk","бурундук"], ["🦔","hedgehog","еж"], ["🐾","paw","лапы следы"]
        ],
        food: [
            ["🍏","green apple","яблоко зеленое"], ["🍎","apple","яблоко"], ["🍐","pear","груша"],
            ["🍊","orange","апельсин мандарин"], ["🍋","lemon","лимон"], ["🍌","banana","банан"],
            ["🍉","watermelon","арбуз"], ["🍇","grapes","виноград"], ["🍓","strawberry","клубника"],
            ["🫐","blueberries","черника"], ["🍒","cherries","вишня"], ["🍑","peach","персик"],
            ["🥭","mango","манго"], ["🍍","pineapple","ананас"], ["🥥","coconut","кокос"],
            ["🥝","kiwi","киви"], ["🍅","tomato","помидор"], ["🥑","avocado","авокадо"],
            ["🥦","broccoli","брокколи"], ["🥒","cucumber","огурец"], ["🌶️","pepper","перец острый"],
            ["🌽","corn","кукуруза"], ["🥕","carrot","морковь"], ["🥔","potato","картошка"],
            ["🥐","croissant","круассан"], ["🍞","bread","хлеб"], ["🥖","baguette","багет"],
            ["🧀","cheese","сыр"], ["🥚","egg","яйцо"], ["🍳","cooking","яичница готовлю"],
            ["🥞","pancakes","блины"], ["🧇","waffle","вафля"], ["🥓","bacon","бекон"],
            ["🥩","steak","стейк мясо"], ["🍗","poultry","курица ножка"], ["🌭","hotdog","хотдог"],
            ["🍔","burger","бургер"], ["🍟","fries","картошка фри"], ["🍕","pizza","пицца"],
            ["🥪","sandwich","сэндвич"], ["🌮","taco","тако"], ["🌯","burrito","буррито"],
            ["🥗","salad","салат"], ["🍝","spaghetti","спагетти паста"], ["🍜","ramen","рамен лапша"],
            ["🍲","stew","суп рагу"], ["🍛","curry","карри"], ["🍣","sushi","суши"],
            ["🍱","bento","бенто"], ["🥟","dumpling","пельмень вареник"], ["🍤","shrimp","креветка"],
            ["🍚","rice","рис"], ["🍦","icecream","мороженое"], ["🍩","donut","пончик"],
            ["🍪","cookie","печенье"], ["🎂","cake","торт день рождения"], ["🍰","shortcake","пирожное"],
            ["🧁","cupcake","капкейк"], ["🥧","pie","пирог"], ["🍫","chocolate","шоколад"],
            ["🍬","candy","конфета"], ["🍭","lollipop","леденец"], ["🍯","honey","мед"],
            ["☕","coffee","кофе"], ["🍵","tea","чай"], ["🍾","champagne","шампанское"],
            ["🍷","wine","вино"], ["🍸","cocktail","коктейль"], ["🍹","tropical","тропический сок"],
            ["🍺","beer","пиво"], ["🍻","cheers","чокаемся пиво"], ["🥂","clink","бокалы шампанское"],
            ["🥃","whiskey","виски"], ["🥤","soda","газировка стакан"], ["🧋","boba","бабл ти"], ["🧊","ice","лед"]
        ],
        activity: [
            ["⚽","soccer","футбол мяч"], ["🏀","basketball","баскетбол"], ["🏈","football","американский футбол"],
            ["⚾","baseball","бейсбол"], ["🎾","tennis","теннис"], ["🏐","volleyball","волейбол"],
            ["🏉","rugby","регби"], ["🎱","8ball","бильярд"], ["🏓","pingpong","пинг понг"],
            ["🏸","badminton","бадминтон"], ["🏒","hockey","хоккей"], ["⛳","golf","гольф"],
            ["🏹","archery","стрельба лук"], ["🎣","fishing","рыбалка"], ["🥊","boxing","бокс"],
            ["🥋","martial","карате"], ["🛹","skateboard","скейт"], ["⛸️","skate","коньки"],
            ["🎿","ski","лыжи"], ["🏂","snowboard","сноуборд"], ["🏋️","weight","штанга"],
            ["🤸","cartwheel","гимнастика"], ["🧘","yoga","йога"], ["🏄","surf","серфинг"],
            ["🏊","swim","плавание"], ["🚴","bike","велосипед"], ["🚵","mtb","горный велосипед"],
            ["🏆","trophy","кубок победа"], ["🥇","gold","золото"], ["🥈","silver","серебро"],
            ["🥉","bronze","бронза"], ["🏅","medal","медаль"], ["🎫","ticket","билет"],
            ["🎪","circus","цирк"], ["🎭","theater","театр"], ["🎨","art","палитра"],
            ["🎬","clapper","кино"], ["🎤","mic","микрофон"], ["🎧","headphones","наушники"],
            ["🎹","piano","пианино"], ["🥁","drum","барабан"], ["🎷","sax","саксофон"],
            ["🎺","trumpet","труба"], ["🎸","guitar","гитара"], ["🎻","violin","скрипка"],
            ["🎲","dice","кубик"], ["♟️","chess","шахматы"], ["🎯","dart","дартс"],
            ["🎳","bowling","боулинг"], ["🎮","game","геймпад"], ["🎰","slot","слот"], ["🧩","puzzle","пазл"]
        ],
        travel: [
            ["🚗","car","машина"], ["🚕","taxi","такси"], ["🚙","suv","внедорожник"],
            ["🚌","bus","автобус"], ["🏎️","race","гонка"], ["🚓","police","полиция"],
            ["🚑","ambulance","скорая"], ["🚒","fire","пожарная"], ["🚐","van","фургон"],
            ["🚚","truck","грузовик"], ["🚜","tractor","трактор"], ["🛴","scooter","самокат"],
            ["🚲","bike","велосипед"], ["🛵","moped","мопед"], ["🏍️","motorcycle","мотоцикл"],
            ["🚨","siren","сирена"], ["🚄","bullet","поезд"], ["🚂","loco","паровоз"],
            ["🚇","metro","метро"], ["✈️","plane","самолет"], ["🛫","takeoff","взлет"],
            ["🛬","landing","посадка"], ["🚀","rocket","ракета"], ["🛸","ufo","нло"],
            ["🚁","helicopter","вертолет"], ["🛶","canoe","каноэ"], ["⛵","sail","парусник"],
            ["🚤","speedboat","катер"], ["🚢","ship","корабль"], ["⚓","anchor","якорь"],
            ["⛽","fuel","заправка"], ["🚧","construction","стройка"], ["🚦","traffic light","светофор"],
            ["🗺️","map","карта"], ["🗿","moai","моаи"], ["🗽","liberty","статуя"],
            ["🗼","tower","башня"], ["🏰","castle","замок"], ["🏟️","stadium","стадион"],
            ["🎡","ferris","колесо"], ["🎢","roller","горки"], ["⛲","fountain","фонтан"],
            ["🏖️","beach","пляж"], ["🏝️","island","остров"], ["🌋","volcano","вулкан"],
            ["⛰️","mountain","гора"], ["🏕️","camp","кемпинг"], ["⛺","tent","палатка"],
            ["🏠","house","дом"], ["🏢","office","офис"], ["🏭","factory","завод"],
            ["🏥","hospital","больница"], ["🏦","bank","банк"], ["🏨","hotel","отель"],
            ["🏫","school","школа"], ["⛪","church","церковь"], ["🕌","mosque","мечеть"],
            ["🌅","sunrise","рассвет"], ["🌠","shooting star","звезда"], ["🎆","fireworks","фейерверк"],
            ["🌇","sunset","закат"], ["🌃","night","ночь"], ["🌌","milky way","млечный путь"], ["🌉","bridge","мост"]
        ],
        objects: [
            ["⌚","watch","часы"], ["📱","phone","телефон"], ["💻","laptop","ноутбук"],
            ["⌨️","keyboard","клавиатура"], ["🖥️","desktop","монитор"], ["🖨️","printer","принтер"],
            ["🖱️","mouse","мышь"], ["🕹️","joystick","джойстик"], ["💾","floppy","дискета"],
            ["💿","cd","диск"], ["📀","dvd","dvd"], ["📷","camera","камера"],
            ["📸","flash","вспышка"], ["📹","video","видео"], ["🎥","movie","кино"],
            ["📺","tv","телевизор"], ["📻","radio","радио"], ["🎙️","studio mic","микрофон"],
            ["🧭","compass","компас"], ["⏰","alarm","будильник"], ["⌛","hourglass","часы песочные"],
            ["📡","antenna","антенна"], ["🔋","battery","батарея"], ["🔌","plug","розетка"],
            ["💡","bulb","лампочка идея"], ["🔦","flashlight","фонарик"], ["🕯️","candle","свеча"],
            ["💸","money fly","деньги"], ["💵","dollar","доллар"], ["💶","euro","евро"],
            ["💷","pound","фунт"], ["🪙","coin","монета"], ["💰","moneybag","мешок денег"],
            ["💳","card","карта"], ["💎","gem","алмаз"], ["🔧","wrench","ключ гаечный"],
            ["🔨","hammer","молоток"], ["🛠️","tools","инструменты"], ["⚙️","gear","шестеренка"],
            ["🧲","magnet","магнит"], ["💣","bomb","бомба"], ["🧨","firecracker","петарда"],
            ["🔪","knife","нож"], ["⚔️","swords","мечи"], ["🛡️","shield","щит"],
            ["🔮","crystal ball","шар"], ["🧿","nazar","амулет"], ["🔭","telescope","телескоп"],
            ["🔬","microscope","микроскоп"], ["💊","pill","таблетка"], ["💉","syringe","шприц"],
            ["🧬","dna","днк"], ["🦠","microbe","микроб"], ["🧪","test tube","пробирка"],
            ["🌡️","thermometer","термометр"], ["🧹","broom","метла"], ["🧻","paper","бумага"],
            ["🚽","toilet","туалет"], ["🚿","shower","душ"], ["🛁","bathtub","ванна"],
            ["🧼","soap","мыло"], ["🧽","sponge","губка"], ["🧴","lotion","лосьон"],
            ["🔑","key","ключ"], ["🚪","door","дверь"], ["🪑","chair","стул"],
            ["🛋️","sofa","диван"], ["🛏️","bed","кровать"], ["🧸","teddy","мишка"],
            ["🖼️","frame","рамка"], ["🛍️","bags","пакеты"], ["🛒","cart","корзина"],
            ["🎁","gift","подарок"], ["🎈","balloon","шарик"], ["🎉","party","праздник"],
            ["🎊","confetti","конфетти"], ["✉️","envelope","конверт"], ["📧","email","почта"],
            ["💌","love letter","письмо"], ["📦","package","посылка"], ["🏷️","label","ярлык"],
            ["📜","scroll","свиток"], ["📄","page","страница"], ["📊","chart","график"],
            ["📈","up chart","рост"], ["📉","down chart","падение"], ["📅","calendar","календарь"],
            ["🗑️","trash","мусор"], ["📋","clipboard","планшет"], ["📁","folder","папка"],
            ["📰","news","новости"], ["📓","notebook","тетрадь"], ["📚","books","книги"],
            ["📖","open book","книга"], ["🔖","bookmark","закладка"], ["🔗","link","ссылка"],
            ["📎","paperclip","скрепка"], ["📏","ruler","линейка"], ["📌","pin","кнопка"],
            ["📍","round pin","метка"], ["✂️","scissors","ножницы"], ["✏️","pencil","карандаш"],
            ["📝","memo","заметка"], ["🔍","search","поиск"], ["🔒","lock","замок"], ["🔓","unlock","открыть"]
        ],
        symbols: [
            ["❤️","red heart","сердце любовь"], ["🧡","orange heart","оранжевое"], ["💛","yellow heart","желтое"],
            ["💚","green heart","зеленое"], ["💙","blue heart","синее"], ["💜","purple heart","фиолетовое"],
            ["🖤","black heart","черное"], ["🤍","white heart","белое"], ["🤎","brown heart","коричневое"],
            ["💔","broken heart","разбитое"], ["💕","two hearts","два сердца"], ["💞","revolving hearts","сердца"],
            ["💓","beating heart","бьющееся"], ["💗","growing heart","растущее"], ["💖","sparkling heart","сияющее"],
            ["💘","heart arrow","стрела"], ["💝","heart ribbon","лента"], ["❣️","heart exclamation","восклицание"],
            ["☮️","peace","мир"], ["✝️","cross","крест"], ["☪️","star crescent","полумесяц"],
            ["🕉️","om","ом"], ["☸️","dharma","дхарма"], ["✡️","star david","звезда"],
            ["☯️","yin yang","инь ян"], ["♈","aries","овен"], ["♉","taurus","телец"],
            ["♊","gemini","близнецы"], ["♋","cancer","рак"], ["♌","leo","лев"],
            ["♍","virgo","дева"], ["♎","libra","весы"], ["♏","scorpio","скорпион"],
            ["♐","sagittarius","стрелец"], ["♑","capricorn","козерог"], ["♒","aquarius","водолей"],
            ["♓","pisces","рыбы"], ["⚛️","atom","атом"], ["☢️","radioactive","радиация"],
            ["☣️","biohazard","опасность"], ["❌","cross mark","крест"], ["⭕","circle","круг"],
            ["🛑","stop","стоп"], ["⛔","no entry","въезд запрещен"], ["🚫","prohibited","запрещено"],
            ["💯","hundred","сто"], ["💢","anger","злость"], ["♨️","hotsprings","источники"],
            ["❗","exclamation","восклицание"], ["❓","question","вопрос"], ["‼️","double exclamation","два"],
            ["⁉️","exclamation question","вопрос"], ["⚠️","warning","внимание"], ["🔱","trident","трезубец"],
            ["⚜️","fleur","геральдика"], ["🔰","beginner","новичок"], ["♻️","recycle","переработка"],
            ["✅","check","галочка"], ["❇️","sparkle","искра"], ["✳️","eight spoke","звезда"],
            ["❎","cross button","крест"], ["🌐","globe","глобус"], ["💠","diamond dot","ромб"],
            ["Ⓜ️","metro m","метро"], ["🌀","cyclone","циклон"], ["💤","zzz","сон"],
            ["🏧","atm","банкомат"], ["🚾","wc","туалет"], ["♿","wheelchair","коляска"],
            ["🅿️","parking","парковка"], ["🚹","mens","мужской"], ["🚺","womens","женский"],
            ["🚼","baby","младенец"], ["🚻","restroom","туалет"], ["🎦","cinema","кино"],
            ["📶","signal","связь"], ["ℹ️","info","инфо"], ["🔤","abc","алфавит"],
            ["🆖","ng","нг"], ["🆗","ok","ок"], ["🆙","up","вверх"],
            ["🆒","cool","круто"], ["🆕","new","новый"], ["🆓","free","бесплатно"],
            ["🔢","numbers","цифры"], ["#️⃣","hash","хеш"], ["*️⃣","asterisk","звездочка"],
            ["▶️","play","плей"], ["⏸️","pause","пауза"], ["⏹️","stop","стоп"],
            ["⏺️","record","запись"], ["⏭️","next","след"], ["⏮️","prev","пред"],
            ["⏩","fast forward","вперед"], ["⏪","rewind","назад"], ["🔀","shuffle","шафл"],
            ["🔁","repeat","повтор"], ["🔂","repeat one","повтор один"], ["🔄","refresh","обновить"],
            ["🎵","note","нота"], ["🎶","notes","ноты"], ["➕","plus","плюс"],
            ["➖","minus","минус"], ["➗","divide","деление"], ["✖️","multiply","умножение"],
            ["♾️","infinity","бесконечность"], ["💲","dollar sign","доллар"], ["💱","exchange","обмен"],
            ["™️","tm","тм"], ["©️","copyright","копирайт"], ["®️","registered","рег"],
            ["〰️","wavy dash","волна"], ["➰","curly loop","петля"], ["➿","double loop","петли"],
            ["🔚","end","конец"], ["🔙","back","назад"], ["🔛","on","вкл"],
            ["🔝","top","топ"], ["🔜","soon","скоро"], ["✔️","check mark","галочка"],
            ["☑️","check box","чекбокс"], ["🔘","radio button","кнопка"], ["🔴","red circle","красный"],
            ["🟠","orange circle","оранжевый"], ["🟡","yellow circle","желтый"], ["🟢","green circle","зеленый"],
            ["🔵","blue circle","синий"], ["🟣","purple circle","фиолет"], ["⚫","black circle","черный"],
            ["⚪","white circle","белый"], ["🟤","brown circle","коричневый"], ["🔺","red triangle","треугольник"],
            ["🔻","down triangle","треугольник"], ["🔸","small orange","ромб"], ["🔹","small blue","ромб"],
            ["🔶","orange diamond","ромб"], ["🟥","red square","квадрат"], ["🟧","orange square","квадрат"],
            ["🟨","yellow square","квадрат"], ["🟩","green square","квадрат"], ["🟦","blue square","квадрат"],
            ["🟪","purple square","квадрат"], ["⬛","black square","квадрат"], ["⬜","white square","квадрат"],
            ["🔈","speaker","динамик"], ["🔇","muted","без звука"], ["🔉","speaker low","тихо"],
            ["🔊","speaker loud","громко"], ["🔔","bell","колокол"], ["🔕","bell off","колокол выкл"],
            ["📣","megaphone","мегафон"], ["📢","loudspeaker","громко"], ["💬","speech bubble","реплика"],
            ["💭","thought","мысль"], ["🗯️","anger bubble","злость"], ["♠️","spades","пики"],
            ["♣️","clubs","трефы"], ["♥️","hearts","червы"], ["♦️","diamonds","бубны"],
            ["🃏","joker","джокер"], ["🎴","flower cards","карты"], ["🀄","mahjong","маджонг"]
        ]
    })

    readonly property var all: {
        const out = []
        for (const cat in raw)
            for (const it of raw[cat])
                out.push({ c: it[0], n: it[1], k: it[2], cat })
                return out
    }
    readonly property var byChar: {
        const m = {}
        for (const e of all) m[e.c] = e
            return m
    }

    property var recent: []
    property string cat: "recent"
    property var filtered: []
    property string pending: ""

    function rebuild() {
        const q = search.text.trim().toLowerCase()
        let pool
        if (cat === "recent") pool = recent.map(c => byChar[c]).filter(Boolean)
            else if (cat === "all") pool = all
                else pool = all.filter(e => e.cat === cat)
                    if (q.length)
                        pool = pool.filter(e => e.n.toLowerCase().includes(q) || (e.k || "").toLowerCase().includes(q) || e.c === q)
                        filtered = pool
    }

    function addRecent(ch) {
        recent = [ch].concat(recent.filter(x => x !== ch)).slice(0, 48)
        recentFile.setText(JSON.stringify(recent))
        if (cat === "recent") rebuild()
    }

    function pick(e) {
        if (!e) return
            Quickshell.execDetached(["wl-copy", e.c])
            addRecent(e.c)
            root.opened = false
            pending = e.c
            typeTimer.restart()
    }

    FileView {
        id: recentFile
        path: Quickshell.env("HOME") + "/.cache/quickshell/emoji-recent.json"
        preload: true
        watchChanges: true
        onTextChanged: {
            try { root.recent = JSON.parse(recentFile.text()) || [] } catch (e) { root.recent = [] }
            if (root.opened) root.rebuild()
        }
    }

    Timer {
        id: typeTimer
        interval: 140
        onTriggered: if (root.pending.length) Quickshell.execDetached(["wtype", root.pending])
    }

    IpcHandler {
        target: "emoji"
        function toggle() { root.opened = !root.opened }
        function open() { root.opened = true }
        function close() { root.opened = false }
    }

    onOpenedChanged: {
        if (opened) {
            cat = recent.length ? "recent" : "all"
            search.text = ""
            rebuild()
            search.forceActiveFocus()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: root.opened ? 0.45 : 0
        Behavior on opacity { NumberAnimation { duration: 160 } }
        MouseArea { anchors.fill: parent; onClicked: root.opened = false }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 440
        height: Math.max(250, Math.min(520, root.chrome + root.gridH))
        radius: 16
        color: root.cSurface
        border.width: 1
        border.color: root.cOutline
        opacity: root.opened ? 1 : 0
        scale: root.opened ? 1 : 0.96
        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "Эмодзи"
                    color: root.cOnSurface
                    font.family: root.uiFont
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }
                Text {
                    text: root.filtered.length
                    color: root.cMuted
                    font.family: root.uiFont
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "Esc"
                    color: root.cMuted
                    font.family: root.uiFont
                    font.pixelSize: 11
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 38
                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: "#000000"
                    border.width: 1
                    border.color: search.activeFocus ? root.cPrimary : root.cOutline
                    Behavior on border.color { ColorAnimation { duration: 120 } }
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: "🔍"
                    font.family: root.emojiFont
                    font.pixelSize: 14
                    opacity: 0.7
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 36
                    anchors.verticalCenter: parent.verticalCenter
                    visible: search.text.length === 0
                    text: "Поиск: smile, сердце, coffee…"
                    color: root.cMuted
                    font.family: root.uiFont
                    font.pixelSize: 13
                }
                TextField {
                    id: search
                    anchors.fill: parent
                    anchors.leftMargin: 36
                    anchors.rightMargin: 12
                    color: root.cOnSurface
                    font.family: root.uiFont
                    font.pixelSize: 13
                    background: null
                    verticalAlignment: TextInput.AlignVCenter
                    onTextChanged: root.rebuild()
                    Keys.onReturnPressed: root.pick(root.filtered[0])
                    Keys.onEscapePressed: root.opened = false
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 32
                Flickable {
                    id: chipsFlick
                    anchors.fill: parent
                    contentWidth: chips.width
                    contentHeight: 32
                    flickableDirection: Flickable.HorizontalFlick
                    boundsBehavior: Flickable.StopAtBounds
                    clip: true
                    ScrollBar.horizontal: ScrollBar { policy: ScrollBar.AlwaysOff }
                    Row {
                        id: chips
                        spacing: 6
                        Repeater {
                            model: root.categories
                            delegate: Rectangle {
                                height: 28
                                width: chipRow.width + 18
                                radius: 14
                                color: root.cat === modelData.id ? root.cPrimary : (chipHover.hovered ? root.cOutline : "#000000")
                                Behavior on color { ColorAnimation { duration: 120 } }
                                Row {
                                    id: chipRow
                                    anchors.centerIn: parent
                                    spacing: 6
                                    Text {
                                        text: modelData.icon
                                        font.family: root.emojiFont
                                        font.pixelSize: 13
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: modelData.label
                                        color: root.cat === modelData.id ? root.cOnPrimary : root.cOnSurface
                                        font.family: root.uiFont
                                        font.pixelSize: 12
                                        font.weight: root.cat === modelData.id ? Font.DemiBold : Font.Medium
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                                HoverHandler { id: chipHover }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: { root.cat = modelData.id; root.rebuild() }
                                }
                            }
                        }
                    }
                }
                // подсказка «ещё есть» справа
                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 28
                    visible: chipsFlick.contentWidth > chipsFlick.width
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Qt.rgba(0, 0, 0, 0) }
                        GradientStop { position: 1; color: root.cSurface }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Text {
                    anchors.centerIn: parent
                    visible: root.filtered.length === 0
                    text: root.cat === "recent" && !search.text.length ? "Пока пусто — выбери эмодзи" : "Ничего не найдено"
                    color: root.cMuted
                    font.family: root.uiFont
                    font.pixelSize: 13
                }

                GridView {
                    id: grid
                    anchors.fill: parent
                    clip: true
                    model: root.filtered.length
                    cellWidth: width / root.cols
                    cellHeight: cellWidth
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar {
                        id: vbar
                        policy: ScrollBar.AsNeeded
                        implicitWidth: 6
                        contentItem: Rectangle {
                            implicitWidth: 4
                            radius: 2
                            color: vbar.pressed ? root.cPrimary : root.cMuted
                            opacity: vbar.pressed ? 0.9 : (vbar.hovered ? 0.55 : 0.28)
                            Behavior on opacity { NumberAnimation { duration: 140 } }
                        }
                        background: Item {}
                    }
                    delegate: Item {
                        width: grid.cellWidth
                        height: grid.cellHeight
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width - 8
                            height: parent.height - 8
                            radius: 10
                            color: cellHover.hovered ? root.cOutline : "transparent"
                            scale: cellArea.pressed ? 0.85 : (cellHover.hovered ? 1.06 : 1.0)
                            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutBack } }
                            Behavior on color { ColorAnimation { duration: 100 } }
                            Text {
                                anchors.centerIn: parent
                                text: root.filtered[index] ? root.filtered[index].c : ""
                                font.family: root.emojiFont
                                font.pixelSize: 26
                            }
                            HoverHandler { id: cellHover }
                            MouseArea {
                                id: cellArea
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.pick(root.filtered[index])
                            }
                        }
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                text: "Enter — вставить первый · клик — вставить + клипборд · Esc / клик мимо — закрыть"
                color: root.cMuted
                font.family: root.uiFont
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }
    }
}
