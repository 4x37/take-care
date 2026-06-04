module PracticesHelper
  def dial_codes
    DIAL_CODES
  end

  def all_countries
    COUNTRIES
  end

  DIAL_CODES = [
    ["Afghanistan (+93)", "+93"],
    ["Albania (+355)", "+355"],
    ["Algeria (+213)", "+213"],
    ["Andorra (+376)", "+376"],
    ["Angola (+244)", "+244"],
    ["Argentina (+54)", "+54"],
    ["Armenia (+374)", "+374"],
    ["Australia (+61)", "+61"],
    ["Austria (+43)", "+43"],
    ["Azerbaijan (+994)", "+994"],
    ["Bahamas (+1-242)", "+1-242"],
    ["Bahrain (+973)", "+973"],
    ["Bangladesh (+880)", "+880"],
    ["Belarus (+375)", "+375"],
    ["Belgium (+32)", "+32"],
    ["Belize (+501)", "+501"],
    ["Benin (+229)", "+229"],
    ["Bolivia (+591)", "+591"],
    ["Bosnia and Herzegovina (+387)", "+387"],
    ["Botswana (+267)", "+267"],
    ["Brazil (+55)", "+55"],
    ["Bulgaria (+359)", "+359"],
    ["Burkina Faso (+226)", "+226"],
    ["Cambodia (+855)", "+855"],
    ["Cameroon (+237)", "+237"],
    ["Canada (+1)", "+1"],
    ["Chile (+56)", "+56"],
    ["China (+86)", "+86"],
    ["Colombia (+57)", "+57"],
    ["Congo (+242)", "+242"],
    ["Costa Rica (+506)", "+506"],
    ["Croatia (+385)", "+385"],
    ["Cuba (+53)", "+53"],
    ["Cyprus (+357)", "+357"],
    ["Czech Republic (+420)", "+420"],
    ["Denmark (+45)", "+45"],
    ["Dominican Republic (+1-809)", "+1-809"],
    ["Ecuador (+593)", "+593"],
    ["Egypt (+20)", "+20"],
    ["El Salvador (+503)", "+503"],
    ["Estonia (+372)", "+372"],
    ["Ethiopia (+251)", "+251"],
    ["Finland (+358)", "+358"],
    ["France (+33)", "+33"],
    ["Georgia (+995)", "+995"],
    ["Germany (+49)", "+49"],
    ["Ghana (+233)", "+233"],
    ["Greece (+30)", "+30"],
    ["Guatemala (+502)", "+502"],
    ["Honduras (+504)", "+504"],
    ["Hong Kong (+852)", "+852"],
    ["Hungary (+36)", "+36"],
    ["Iceland (+354)", "+354"],
    ["India (+91)", "+91"],
    ["Indonesia (+62)", "+62"],
    ["Iran (+98)", "+98"],
    ["Iraq (+964)", "+964"],
    ["Ireland (+353)", "+353"],
    ["Israel (+972)", "+972"],
    ["Italy (+39)", "+39"],
    ["Jamaica (+1-876)", "+1-876"],
    ["Japan (+81)", "+81"],
    ["Jordan (+962)", "+962"],
    ["Kazakhstan (+7)", "+7"],
    ["Kenya (+254)", "+254"],
    ["Kuwait (+965)", "+965"],
    ["Latvia (+371)", "+371"],
    ["Lebanon (+961)", "+961"],
    ["Libya (+218)", "+218"],
    ["Lithuania (+370)", "+370"],
    ["Luxembourg (+352)", "+352"],
    ["Malaysia (+60)", "+60"],
    ["Malta (+356)", "+356"],
    ["Mexico (+52)", "+52"],
    ["Moldova (+373)", "+373"],
    ["Monaco (+377)", "+377"],
    ["Mongolia (+976)", "+976"],
    ["Morocco (+212)", "+212"],
    ["Mozambique (+258)", "+258"],
    ["Myanmar (+95)", "+95"],
    ["Namibia (+264)", "+264"],
    ["Nepal (+977)", "+977"],
    ["Netherlands (+31)", "+31"],
    ["New Zealand (+64)", "+64"],
    ["Nicaragua (+505)", "+505"],
    ["Nigeria (+234)", "+234"],
    ["North Korea (+850)", "+850"],
    ["Norway (+47)", "+47"],
    ["Oman (+968)", "+968"],
    ["Pakistan (+92)", "+92"],
    ["Panama (+507)", "+507"],
    ["Paraguay (+595)", "+595"],
    ["Peru (+51)", "+51"],
    ["Philippines (+63)", "+63"],
    ["Poland (+48)", "+48"],
    ["Portugal (+351)", "+351"],
    ["Qatar (+974)", "+974"],
    ["Romania (+40)", "+40"],
    ["Russia (+7)", "+7"],
    ["Saudi Arabia (+966)", "+966"],
    ["Senegal (+221)", "+221"],
    ["Serbia (+381)", "+381"],
    ["Singapore (+65)", "+65"],
    ["Slovakia (+421)", "+421"],
    ["Slovenia (+386)", "+386"],
    ["Somalia (+252)", "+252"],
    ["South Africa (+27)", "+27"],
    ["South Korea (+82)", "+82"],
    ["Spain (+34)", "+34"],
    ["Sri Lanka (+94)", "+94"],
    ["Sudan (+249)", "+249"],
    ["Sweden (+46)", "+46"],
    ["Switzerland (+41)", "+41"],
    ["Syria (+963)", "+963"],
    ["Taiwan (+886)", "+886"],
    ["Tanzania (+255)", "+255"],
    ["Thailand (+66)", "+66"],
    ["Tunisia (+216)", "+216"],
    ["Turkey (+90)", "+90"],
    ["Uganda (+256)", "+256"],
    ["Ukraine (+380)", "+380"],
    ["United Arab Emirates (+971)", "+971"],
    ["United Kingdom (+44)", "+44"],
    ["United States (+1)", "+1"],
    ["Uruguay (+598)", "+598"],
    ["Uzbekistan (+998)", "+998"],
    ["Venezuela (+58)", "+58"],
    ["Vietnam (+84)", "+84"],
    ["Yemen (+967)", "+967"],
    ["Zambia (+260)", "+260"],
    ["Zimbabwe (+263)", "+263"]
  ].freeze

  COUNTRIES = %w[
    Afghanistan Albania Algeria Andorra Angola Argentina Armenia Australia
    Austria Azerbaijan Bahamas Bahrain Bangladesh Belarus Belgium Belize
    Benin Bolivia Bosnia\ and\ Herzegovina Botswana Brazil Bulgaria
    Burkina\ Faso Cambodia Cameroon Canada Chile China Colombia Congo
    Costa\ Rica Croatia Cuba Cyprus Czech\ Republic Denmark
    Dominican\ Republic Ecuador Egypt El\ Salvador Estonia Ethiopia
    Finland France Georgia Germany Ghana Greece Guatemala Honduras
    Hong\ Kong Hungary Iceland India Indonesia Iran Iraq Ireland Israel
    Italy Jamaica Japan Jordan Kazakhstan Kenya Kuwait Latvia Lebanon
    Libya Lithuania Luxembourg Malaysia Malta Mexico Moldova Monaco
    Mongolia Morocco Mozambique Myanmar Namibia Nepal Netherlands
    New\ Zealand Nicaragua Nigeria North\ Korea Norway Oman Pakistan
    Panama Paraguay Peru Philippines Poland Portugal Qatar Romania Russia
    Saudi\ Arabia Senegal Serbia Singapore Slovakia Slovenia Somalia
    South\ Africa South\ Korea Spain Sri\ Lanka Sudan Sweden Switzerland
    Syria Taiwan Tanzania Thailand Tunisia Turkey Uganda Ukraine
    United\ Arab\ Emirates United\ Kingdom United\ States Uruguay
    Uzbekistan Venezuela Vietnam Yemen Zambia Zimbabwe
  ].map { |c| c.gsub("\\", "") }.freeze

  def formatted_timezones
    ActiveSupport::TimeZone.all.map do |tz|
      offset = tz.formatted_offset
      ["(UTC#{offset}) #{tz.name}", tz.tzinfo.name]
    end
  end
end
