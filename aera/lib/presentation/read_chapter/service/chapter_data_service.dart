// ─── chapter_data_service.dart ───────────────────────────────────────────────
// Singleton that holds ALL local/static chapter content.
// Nothing changed – this is the original file kept as-is.
// ─────────────────────────────────────────────────────────────────────────────

import '../models/chapter_models.dart';

class ChapterDataService {
  // Singleton pattern
  static final ChapterDataService _instance = ChapterDataService._internal();
  factory ChapterDataService() => _instance;
  ChapterDataService._internal();

  final Map<int, ChapterData> _chapters = {};

  void initializeData() {
    _chapters.clear();

    _chapters[1] = _createChapter1();
    _chapters[2] = _createChapter2();
    _chapters[3] = _createChapter3();
    _chapters[4] = _createChapter4();
    _chapters[5] = _createChapter5();
    _chapters[6] = _createChapter6();
    _chapters[7] = _createChapter7();
    _chapters[8] = _createChapter8();
    _chapters[9] = _createChapter9();
    _chapters[10] = _createChapter10();
    _chapters[11] = _createChapter11();
    _chapters[12] = _createChapter12();
    _chapters[13] = _createChapter13();
    _chapters[14] = _createChapter14();
    _chapters[15] = _createChapter15();
    _chapters[16] = _createChapter16();
    _chapters[17] = _createChapter17();
    _chapters[18] = _createChapter18();
    _chapters[19] = _createChapter19();
    _chapters[20] = _createChapter20();
  }

  ChapterData? getChapter(int id) => _chapters[id];

  List<ChapterData> getAllChapters() => _chapters.values.toList();

  Map<int, String> getChapterTitles() {
    return Map.fromEntries(
      _chapters.entries.map((e) => MapEntry(e.key, e.value.title)),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // CHAPTER 1
  // ══════════════════════════════════════════════════════════════════════════
  ChapterData _createChapter1() {
    return ChapterData(
      id: 1,
      title: "Shop Safety and Hazardous Waste Management",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Goals"),
                ContentBlock.description(
                  "By the end of this chapter, you should be able to:\n"
                      "• Understand workplace safety requirements\n"
                      "• Identify hazardous materials\n"
                      "• Follow proper waste disposal procedures\n"
                      "• Implement best management practices",
                ),
              ],
            ),
          ],
          relatedImages: [],
        ),
        TopicData(
          title: "Introduction",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Introduction to Shop Safety"),
                ContentBlock.description(
                  "Shop safety is paramount in any automotive repair facility. "
                      "This chapter covers essential safety practices and regulatory compliance. "
                      "Understanding and implementing proper safety procedures protects both workers "
                      "and the environment.",
                ),
              ],
            ),
          ],
          relatedImages: [],
        ),
        TopicData(
          title: "Best Management Practices",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Best Management Practices"),
                ContentBlock.description(
                  "The measures required to manage hazardous wastes are referred to as "
                      "Best Management Practices. Regulatory compliance requires the efforts "
                      "of both management and employees. Aside from regulations, worker health "
                      "and safety and the health of the environment require that these efforts "
                      "be conscientious. While state and local requirements vary, following the "
                      "guidelines below assures safe handling and greatly diminishes the likelihood "
                      "of being found in noncompliance with regulations.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Work Stations"),
                ContentBlock.description(
                  "1. Change fluids or perform cooling systems services and repairs only in "
                      "covered workstations. Working outdoors increases the possibility of fluids "
                      "getting into storm drains or ground water.\n\n",
                ),
                ContentBlock.figure(
                  path: "assets/images/fig1.jpeg",
                  caption: "Fig.6-3",
                ),
                ContentBlock.description(
                  "2. Take all necessary precautions to capture fluids and wipe up spills prior "
                      "to mopping floors. Since mop water is disposed of in sewers, using mops to "
                      "clean up excessive quantities of oil adds to wastewater treatment problems. "
                      "Use absorbents and then wipe with shop towels prior to mopping.",
                ),
                ContentBlock.figure(
                  path: "assets/images/fig1.jpeg",
                  caption: "Fig.6-3",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.description(
                  "3. Drain and recycle all fluids from engine and transmission cores before "
                      "shipping or storage. This reduces the potential for spilled oil getting into "
                      "storm drains or ground water.\n\n"
                      "4. Dump mop water only into drains directed to sewers.",
                ),
                ContentBlock.header("Shop Towels"),
                ContentBlock.description(
                  "1. Use cotton shop towels. Once used, disposable towels become hazardous waste.\n\n"
                      "2. Store cotton shop towels in fireproof metal cans after use   "
                      "While working, technicians can collect used towels in a plastic bag in their toolboxes.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.figure(
                  path: "assets/images/fig1.jpeg",
                  caption: "Fig.6-3",
                ),
                ContentBlock.header("Oils, Fluids, and Coolants"),
                ContentBlock.description(
                  "1. Drain engine oils and transmission fluids into double containment units "
                      "(see Fig.1-17). Cover the primary container when not in use and keep the "
                      "secondary side clean.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.figure(
                  path: "assets/images/Fig.1-17.jpeg",
                  caption: "Fig.1-17 Double containment for drain oil",
                ),
                ContentBlock.description(
                  "2. Capture coolant and store in a separate double containment unit (see Fig.1-18).",
                ),
                ContentBlock.figure(
                  path: "assets/images/Fig.1-18.jpeg",
                  caption:
                  "Fig.1-18 Double containment unit to capture and recycle coolant with labels",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.description(
                  "3. Recycle oils and coolants to conserve resources and to avoid hazardous "
                      "waste disposal handling charges.\n\n"
                      "4. In case of a spill, use absorbents and/or wipe with shop towels before mopping. "
                      "For small spills, wiping with shop towels is preferred since used absorbent "
                      "materials require handling as hazardous waste.\n\n"
                      "5. Report spills of more than one pound (estimated) to management. Regulatory "
                      "agencies generally require that management keep a log of such spills.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Oil Filters"),
                ContentBlock.description(
                  "1. Drain used filters thoroughly by puncturing the case and placing them upright "
                      "in a bucket or barrel. Crushing them is even better since more can be collected "
                      "per barrel thereby reducing the cost of hauling (see Fig.1-19).",
                ),
                ContentBlock.figure(
                  path: "assets/images/Fig.1-19.jpg",
                  caption: "Fig.1-19 An oil filter crusher",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.description(
                  "2. Collect drained or crushed filters in a closed top barrel and store in a dry "
                      "place. These materials are recyclable.",
                ),
                ContentBlock.header("Solvent"),
                ContentBlock.description(
                  "1. Work only in approved solvent cleaning stations that meet requirements for "
                      "vapor control and fire safety. This typically means a limited sized opening over "
                      "the reservoir and a lid equipped with a fusible link that drops over the tank in "
                      "case of fire (see Fig.1-20).",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.figure(
                  path: "assets/images/Fig.1-20.jpg",
                  caption:
                  "Fig.1-20 A solvent cleaning station with vapor control and fire safety lid",
                ),
                ContentBlock.description(
                  "2. Report spills of more than one pound (estimated) to management, as a log of "
                      "such spills is generally required.\n\n"
                      "3. Always keep the lid closed when not actively using the solvent tank to prevent "
                      "vapor escape and reduce fire risk.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Friction Materials"),
                ContentBlock.description(
                  "1. Assume that all friction materials including clutches and brakes contain asbestos.\n\n"
                      "2. Wash all flywheels, clutches and brake drums or rotors before machining them and "
                      "wash hands after handling. This reduces the possibility of inhaling or ingesting asbestos.\n\n"
                      "3. Place all used clutches and other friction materials in a closed barrel and store in "
                      "a dry place. These materials are recyclable or can often be returned to rebuilders as cores.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Batteries"),
                ContentBlock.description(
                  "1. To reduce handling, charge batteries while still in the vehicle if possible.\n\n"
                      "2. If removed from the vehicle, place them in a plastic secondary container "
                      "(non-metallic) to protect against spills containing acid and lead (see Fig.1-21).",
                ),
                ContentBlock.figure(
                  path: "assets/images/Fig.1-21.jpg",
                  caption:
                  "Fig.1-21 Battery temporarily placed in a plastic bin",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.description(
                  "3. Store battery cores separate from other materials in a secondary containment unit "
                      "(see Fig.1-22). Battery cores are recyclable.",
                ),
                ContentBlock.figure(
                  path: "assets/images/Fig.1-22.jpeg",
                  caption: "Fig.1-22 Double containment for battery cores",
                ),
              ],
            ),
          ],
          relatedImages: [
            FigureData(
              imagePath: "assets/images/Fig.1-17.jpeg",
              title: "Fig.1-17",
            ),
            FigureData(
              imagePath: "assets/images/Fig.1-18.jpeg",
              title: "Fig.1-18",
            ),
            FigureData(
              imagePath: "assets/images/Fig.1-19.jpg",
              title: "Fig.1-19",
            ),
            FigureData(
              imagePath: "assets/images/Fig.1-20.jpg",
              title: "Fig.1-20",
            ),
            FigureData(
              imagePath: "assets/images/Fig.1-21.jpg",
              title: "Fig.1-21",
            ),
            FigureData(
              imagePath: "assets/images/Fig.1-22.jpeg",
              title: "Fig.1-22",
            ),
          ],
        ),
        TopicData(
          title: "Summary",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Chapter Summary"),
                ContentBlock.description(
                  "In this chapter, we covered essential shop safety practices and hazardous waste "
                      "management procedures. Key takeaways include:\n\n"
                      "• Always work in covered workstations when handling fluids\n"
                      "• Use proper containment systems for all hazardous materials\n"
                      "• Follow recycling procedures to protect the environment\n"
                      "• Report spills promptly and maintain proper documentation\n"
                      "• Store materials safely using appropriate containers\n\n"
                      "Remember: Safety is everyone's responsibility. Following these best management "
                      "practices protects you, your coworkers, and the environment.",
                ),
              ],
            ),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // CHAPTER 2
  // ══════════════════════════════════════════════════════════════════════════
  ChapterData _createChapter2() {
    return ChapterData(
      id: 2,
      title: "Fundamentals of Machining",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Chapter Goals"),
                ContentBlock.description(
                  "By the end of this chapter, you will:\n"
                      "• Understand basic machining principles\n"
                      "• Learn proper tool usage and maintenance\n"
                      "• Master fundamental machining operations\n"
                      "• Develop safe machining practices\n"
                      "• Recognize common machining defects and how to avoid them",
                ),
              ],
            ),
          ],
          relatedImages: [],
        ),
        TopicData(
          title: "Machine Shop Safety",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Introduction to Machine Shop Safety"),
                ContentBlock.description(
                  "Working around machine tools involves rotating parts, sharp edges, "
                      "and heavy materials. Safety begins with awareness and consistent use "
                      "of proper procedures.\n\n"
                      "Every machinist must understand:\n"
                      "• Personal protective equipment (PPE)\n"
                      "• Safe clothing and behavior\n"
                      "• Safe work area organization\n"
                      "• Emergency procedures",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Personal Protective Equipment (PPE)"),
                ContentBlock.description(
                  "PPE for machining typically includes:\n\n"
                      "• Safety glasses or goggles – Always worn when machines are running.\n"
                      "• Hearing protection – Earplugs or earmuffs in noisy shops.\n"
                      "• Safety shoes – To protect from dropped tools or parts.\n"
                      "• Gloves – Used with care; generally avoided when working near rotating parts.\n\n"
                      "Loose jewelry, long hair, and loose clothing must be secured or removed.\n"
                      "Long hair should be tied back or covered to avoid entanglement in rotating tools.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Safe Behavior in the Shop"),
                ContentBlock.description(
                  "Safe behavior includes:\n"
                      "• Never operating a machine without training and authorization.\n"
                      "• Never leaving a running machine unattended.\n"
                      "• Keeping hands away from rotating tools and moving parts.\n"
                      "• Using brushes or tools to remove chips, not bare hands.\n"
                      "• Keeping work areas clean and free of oil spills and scrap.\n\n"
                      "Horseplay has no place in the machine shop. Distractions and careless actions "
                      "can cause serious injuries.",
                ),
              ],
            ),
          ],
          relatedImages: [
            FigureData(
              imagePath: "assets/images/Fig.1-19.jpg",
              title: "Fig.1-19 Machine Shop Safety Overview",
            ),
          ],
        ),
        TopicData(
          title: "Cutting Tool Basics",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("What Is Machining?"),
                ContentBlock.description(
                  "Machining is the controlled removal of material using cutting tools. "
                      "Common machining operations include turning, milling, drilling, and grinding.\n\n"
                      "All cutting operations share the same goal: create accurate shapes and surfaces "
                      "by controlling the movement of the tool relative to the workpiece.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Cutting Tool Materials"),
                ContentBlock.description(
                  "Cutting tools are made from materials that can withstand high temperatures, "
                      "friction, and impact. Common tool materials include:\n\n"
                      "• High-speed steel (HSS) – Tough and inexpensive; used for drills, taps, and some lathe tools.\n"
                      "• Carbide – Hard and wear-resistant; used where higher cutting speeds are needed.\n"
                      "• Ceramic and CBN – Used for very hard materials and high production machining.\n\n"
                      "Tool selection depends on the workpiece material, required surface finish, "
                      "and production volume.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Tool Geometry and Chip Formation"),
                ContentBlock.description(
                  "Cutting tools are designed with specific geometries:\n"
                      "• Rake angle – Affects chip flow and cutting forces.\n"
                      "• Clearance angle – Prevents rubbing between the tool and work surface.\n"
                      "• Nose radius – Influences surface finish and tool strength.\n\n"
                      "In most machining operations, a wedge-shaped tool shears material from the workpiece. "
                      "The removed material forms chips, which must be controlled and safely removed.",
                ),
              ],
            ),
          ],
          relatedImages: [
            FigureData(
              imagePath: "assets/images/Fig.1-19.jpg",
              title: "Fig.1-19 Basic Cutting Tool Geometry",
            ),
          ],
        ),
        TopicData(
          title: "Lathe Operations",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("The Engine Lathe"),
                ContentBlock.description(
                  "The engine lathe is one of the most versatile machines in the shop. "
                      "It rotates the workpiece while a cutting tool moves along it to create "
                      "cylindrical shapes.\n\n"
                      "Common lathe operations include:\n"
                      "• Turning – Reducing diameter.\n"
                      "• Facing – Creating a flat surface at the end of a part.\n"
                      "• Grooving – Cutting narrow slots.\n"
                      "• Threading – Cutting external or internal threads.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Lathe Setup and Work Holding"),
                ContentBlock.description(
                  "Workpieces can be held in:\n"
                      "• Three-jaw chucks – Self-centering; used for round stock.\n"
                      "• Four-jaw chucks – Independently adjustable; used for irregular shapes.\n"
                      "• Collects – Provide accurate centering for small round parts.\n"
                      "• Between centers – Used for long shafts requiring support.\n\n"
                      "The cutting tool is mounted in the tool post and adjusted to center height. "
                      "Incorrect tool height can cause poor surface finish or tool breakage.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Speeds, Feeds, and Depth of Cut"),
                ContentBlock.description(
                  "Lathe performance depends on three basic cutting parameters:\n\n"
                      "• Cutting speed – Surface speed at the work diameter, usually given in surface feet per minute (sfm) or m/min.\n"
                      "• Feed rate – Distance the tool advances per revolution.\n"
                      "• Depth of cut – Thickness of material removed in one pass.\n\n"
                      "Too high a speed can overheat tools; too low a speed reduces productivity. "
                      "Feed and depth of cut must be chosen based on tool strength, machine power, and desired finish.",
                ),
              ],
            ),
          ],
          relatedImages: [],
        ),
        TopicData(
          title: "Milling Operations",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Introduction to Milling Machines"),
                ContentBlock.description(
                  "Milling machines use a rotating multi-edge cutter to remove material. "
                      "The workpiece is usually secured to a table that can move in the X, Y, and Z directions.\n\n"
                      "Common types of milling machines:\n"
                      "• Vertical knee mill\n"
                      "• Horizontal mill\n"
                      "• CNC machining center",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Basic Milling Operations"),
                ContentBlock.description(
                  "Typical milling operations include:\n\n"
                      "• Face milling – Produces flat surfaces using the face of the cutter.\n"
                      "• Peripheral (slab) milling – Uses the periphery of the cutter for long, straight cuts.\n"
                      "• Slotting – Cuts keyways and slots.\n"
                      "• Pocketing – Removes material from internal cavities.\n\n"
                      "In engine work, milling is often used to resurface cylinder heads, blocks, and manifolds.",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Work Holding in Milling"),
                ContentBlock.description(
                  "Workpieces are held using:\n"
                      "• Machine vises – Most common, with parallels to support parts.\n"
                      "• Clamping kits – Used to secure large or irregular parts to the table.\n"
                      "• Special fixtures – Designed for repeat production or complex parts.\n\n"
                      "Proper clamping prevents movement, chatter, and dimensional errors.",
                ),
              ],
            ),
          ],
          relatedImages: [
            FigureData(
              imagePath: "assets/images/Fig.1-18.jpeg",
              title: "Fig.1-18",
            ),
          ],
        ),
        TopicData(
          title: "Drilling and Reaming",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Drilling Basics"),
                ContentBlock.description(
                  "Drilling creates round holes using a rotating multi-edge tool called a drill bit. "
                      "In engine work, drilling is used for bolt holes, oil passages, and repair operations.\n\n"
                      "Key drilling considerations:\n"
                      "• Correct drill speed and feed\n"
                      "• Proper center punching or spotting\n"
                      "• Use of cutting fluid\n"
                      "• Chip evacuation, especially in deep holes",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Reaming for Accuracy"),
                ContentBlock.description(
                  "Reaming is used after drilling to bring a hole to an accurate diameter and improve surface finish.\n\n"
                      "Guidelines for reaming:\n"
                      "• Drill slightly undersize, then ream to final size.\n"
                      "• Use slower speeds and lighter feeds than drilling.\n"
                      "• Ensure alignment between the drilled and reaming operations.\n\n"
                      "Reamers are common in engine rebuilding for precision fits such as valve guides and bushings.",
                ),
              ],
            ),
          ],
          relatedImages: [
            FigureData(
              imagePath: "assets/images/Fig.1-18.jpeg",
              title: "Fig.1-18",
            ),
          ],
        ),
        TopicData(
          title: "Summary",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Chapter Summary"),
                ContentBlock.description(
                  "In this chapter, you learned the fundamentals of machining operations used in engine rebuilding:\n\n"
                      "• Safety is the first priority in any machine shop.\n"
                      "• Cutting tools must be selected and used based on material, geometry, and cutting conditions.\n"
                      "• Lathe operations include turning, facing, and threading.\n"
                      "• Milling operations produce flat and contoured surfaces with rotating cutters.\n"
                      "• Drilling and reaming create and refine accurate holes.\n\n"
                      "A solid understanding of these fundamentals prepares you for more advanced machining "
                      "tasks in later chapters.",
                ),
              ],
            ),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // CHAPTER 3
  // ══════════════════════════════════════════════════════════════════════════
  ChapterData _createChapter3() {
    return ChapterData(
      id: 3,
      title: "Measuring Tools",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Learning Objectives"),
                ContentBlock.description(
                  "By the end of this chapter, you should be able to:\n"
                      "• Identify common precision measuring tools used in engine machining\n"
                      "• Read micrometers and vernier calipers accurately\n"
                      "• Use dial indicators to measure runout and movement\n"
                      "• Understand the importance of tool calibration and handling",
                ),
              ],
            ),
          ],
          relatedImages: [],
        ),
        TopicData(
          title: "Introduction",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Precision Measurement"),
                ContentBlock.description(
                  "Accurate measurements are essential in engine rebuilding. Clearances are often "
                      "specified in thousandths of an inch or hundredths of a millimeter. "
                      "Using precision measuring tools correctly ensures that parts fit and function as designed.",
                ),
              ],
            ),
          ],
          relatedImages: [],
        ),
        TopicData(
          title: "Micrometers",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Outside Micrometers"),
                ContentBlock.description(
                  "Outside micrometers are used to measure the outside diameter or thickness of parts. "
                      "They typically measure in ranges such as 0–1\", 1–2\", 2–3\", etc.\n\n"
                      "Reading a micrometer requires understanding:\n"
                      "• The sleeve scale\n"
                      "• The thimble scale\n"
                      "• The vernier (if present) for extra precision",
                ),
              ],
            ),
            ContentPage(
              blocks: [
                ContentBlock.header("Micrometer Handling"),
                ContentBlock.description(
                  "Micrometers must be handled carefully:\n"
                      "• Use the ratchet or friction thimble to apply consistent measuring force.\n"
                      "• Avoid overtightening the spindle against the work.\n"
                      "• Keep the measuring faces clean.\n"
                      "• Store micrometers in protective cases when not in use.\n\n"
                      "Temperature can affect readings, so allow tools and parts to reach room temperature "
                      "for best accuracy.",
                ),
              ],
            ),
          ],
          relatedImages: [
            FigureData(
              imagePath: "assets/images/Fig.1-19.jpg",
              title: "Outside Micrometer",
            ),
          ],
        ),
        TopicData(
          title: "Dial Indicators",
          pages: [
            ContentPage(
              blocks: [
                ContentBlock.header("Using Dial Indicators"),
                ContentBlock.description(
                  "Dial indicators are used to measure small movements, such as runout, endplay, and deflection.\n\n"
                      "In engine work they are commonly used to:\n"
                      "• Check crankshaft runout\n"
                      "• Measure camshaft lobe lift\n"
                      "• Verify gear backlash\n"
                      "• Check main bearing bore alignment",
                ),
              ],
            ),
          ],
          relatedImages: [
            FigureData(
              imagePath: "assets/images/Fig.1-19.jpg",
              title: "Dial Indicator Setup",
            ),
          ],
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // CHAPTERS 4-20  (stub chapters – unchanged)
  // ══════════════════════════════════════════════════════════════════════════
  ChapterData _createChapter4() {
    return ChapterData(
      id: 4,
      title: "Fasteners",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Chapter Objectives"),
              ContentBlock.description(
                "Understand different types of fasteners and their proper application in engine assembly.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter5() {
    return ChapterData(
      id: 5,
      title: "Engine Theory",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Learning Goals"),
              ContentBlock.description(
                "Understand the theoretical principles of internal combustion engine operation.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter6() {
    return ChapterData(
      id: 6,
      title: "Engine Diagnosis",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Diagnostic Skills"),
              ContentBlock.description(
                "Learn systematic approaches to diagnosing engine problems.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter7() {
    return ChapterData(
      id: 7,
      title: "Engine Disassembly",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Disassembly Procedures"),
              ContentBlock.description(
                "Master proper engine disassembly techniques and organization.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter8() {
    return ChapterData(
      id: 8,
      title: "Cleaning Engine Parts",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Cleaning Methods"),
              ContentBlock.description(
                "Learn proper cleaning techniques for various engine components.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter9() {
    return ChapterData(
      id: 9,
      title: "Inspecting Valve Train Components",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Valve Train Inspection"),
              ContentBlock.description(
                "Learn to inspect and evaluate valve train components for wear and damage.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter10() {
    return ChapterData(
      id: 10,
      title: "Inspecting Engine Block Components",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Block Inspection"),
              ContentBlock.description(
                "Master engine block inspection procedures and specifications.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter11() {
    return ChapterData(
      id: 11,
      title: "Crack Detection and Repair",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Crack Detection Methods"),
              ContentBlock.description(
                "Learn various methods for detecting and repairing cracks in engine components.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter12() {
    return ChapterData(
      id: 12,
      title: "Reconditioning Valve Train Components",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Valve Train Reconditioning"),
              ContentBlock.description(
                "Master valve train reconditioning and machining procedures.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter13() {
    return ChapterData(
      id: 13,
      title: "Cylinder Head Exam",
      topics: [
        TopicData(
          title: "Exam Information",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Cylinder Head Exam"),
              ContentBlock.description(
                "This is a comprehensive exam covering chapters 1-12. "
                    "Review all material before attempting this exam.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter14() {
    return ChapterData(
      id: 14,
      title: "Resurfacing Cylinder Heads and Blocks",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Resurfacing Procedures"),
              ContentBlock.description(
                "Learn proper resurfacing techniques for cylinder heads and engine blocks.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter15() {
    return ChapterData(
      id: 15,
      title: "Reconditioning Engine Block Components",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Block Reconditioning"),
              ContentBlock.description(
                "Master engine block reconditioning and machining operations.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter16() {
    return ChapterData(
      id: 16,
      title: "Engine Balancing",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Balancing Principles"),
              ContentBlock.description(
                "Understand engine balancing theory and practice.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter17() {
    return ChapterData(
      id: 17,
      title: "Engine Assembly",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Assembly Procedures"),
              ContentBlock.description(
                "Learn proper engine assembly procedures and torque specifications.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter18() {
    return ChapterData(
      id: 18,
      title: "Preparing Performance Engines",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Performance Building"),
              ContentBlock.description(
                "Master performance engine building techniques and modifications.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter19() {
    return ChapterData(
      id: 19,
      title: "Engine Installation and Break-In",
      topics: [
        TopicData(
          title: "Goals",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Installation and Break-In"),
              ContentBlock.description(
                "Learn proper engine installation procedures and break-in protocols.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }

  ChapterData _createChapter20() {
    return ChapterData(
      id: 20,
      title: "Engine Machinist Exam",
      topics: [
        TopicData(
          title: "Exam Information",
          pages: [
            ContentPage(blocks: [
              ContentBlock.header("Final Exam"),
              ContentBlock.description(
                "This is the comprehensive final exam covering all chapters. "
                    "Review all course material thoroughly before attempting this exam.",
              ),
            ]),
          ],
          relatedImages: [],
        ),
      ],
    );
  }
}