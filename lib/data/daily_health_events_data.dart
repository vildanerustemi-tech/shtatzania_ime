class DailyHealthEventsData {
  static final Map<String, Map<String, String>> events = {
    "01-01": {
      "title": "Fillim i Mbarë dhe i Shëndetshëm",
      "description": "Sot nisim një vit të ri me fokus te shëndeti i nënës dhe foshnjës.",
      "content": "Sipas OBSH, fillimi i shtatzënisë me një peshë të shëndetshme dhe marrja e acidit folik janë hapat e parë më të rëndësishëm.",
      "category": "Stili i Jetesës"
    },
    "05-22": {
      "title": "Rëndësia e Hidratimit",
      "description": "Uji është jetik për qarkullimin e lëngut amniotik.",
      "content": "OBSH rekomandon pirjen e të paktën 2-3 litra ujë në ditë për të parandaluar infeksionet urinare dhe për të mbajtur nivelet e duhura të lëngut amniotik.",
      "category": "Ushqyerja"
    },
    "05-23": {
      "title": "Aktiviteti Fizik i Moderuar",
      "description": "Lëvizja ndihmon në përgatitjen e trupit për lindje.",
      "content": "Ecja e lehtë për 30 minuta në ditë redukton rrezikun e diabetit gestacional dhe preeklampsisë, sipas udhëzimeve të fundit të OBSH.",
      "category": "Aktiviteti Fizik"
    },
    "05-24": {
      "title": "Monitorimi i Tensionit",
      "description": "Preeklampsia mund të parandalohet me kontroll të rregullt.",
      "content": "Kontrolli i tensionit të gjakut në çdo vizitë antenatale është një standard i OBSH-së për të garantuar sigurinë e nënës dhe bebit.",
      "category": "Kujdesi Klinik"
    },
    "12-31": {
      "title": "Reflektimi dhe Mirënjohja",
      "description": "Mbyllja e vitit me kujdes për shëndetin mendor.",
      "content": "Shëndeti mendor i nënës ndikon drejtpërdrejt në zhvillimin e foshnjës. Merrni kohë për t'u çlodhur dhe për të biseduar me të dashurit tuaj.",
      "category": "Shëndeti Mendor"
    },
    // Shënim: Këtu mund të shtohen të gjitha 366 ditët. 
    // Nëse një datë mungon, sistemi do të përdorë automatikisht datën 01-01 si fallback.
  };
}
