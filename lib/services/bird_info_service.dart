class BirdInfoService {
  static final BirdInfoService instance = BirdInfoService._();
  BirdInfoService._();

  /// Get comprehensive bird information based on species name
  BirdInfo getBirdInfo(String species) {
    final key = species.toLowerCase().trim();
    return _birdDatabase[key] ?? _getGenericInfo(species);
  }

  BirdInfo _getGenericInfo(String species) {
    return BirdInfo(
      scientificName: species,
      description: 'A beautiful $species spotted in the wild. '
          'This bird species is known for its unique characteristics and behavior patterns. '
          'Sightings of $species are valuable for understanding local biodiversity and migration patterns.',
      habitat: 'Various habitats depending on species',
      diet: 'Varies by species - typically insects, seeds, or small prey',
      size: 'Medium-sized bird',
      wingspan: 'Typical for species',
      conservationStatus: 'Not assessed',
      behavior: 'Active and alert, typical bird behavior patterns',
      breeding: 'Seasonal breeding, nest construction varies by species',
      callSound: 'Species-specific vocalizations',
      interestingFacts: [
        '$species contributes to the local ecosystem',
        'Each sighting helps track population and migration patterns',
        'Bird watching helps conservation efforts',
      ],
    );
  }

  // Comprehensive bird database
  final Map<String, BirdInfo> _birdDatabase = {
    'pigeon': BirdInfo(
      scientificName: 'Columba livia',
      description:
          'The Rock Dove or Common Pigeon is one of the world\'s most familiar birds. '
          'Originally from Europe, North Africa, and Asia, they have adapted remarkably well to urban environments worldwide. '
          'Pigeons are intelligent birds with excellent navigation abilities and have been used for message carrying throughout history.',
      habitat:
          'Urban areas, parks, farmland, and rocky cliffs. Highly adaptable to human environments.',
      diet:
          'Seeds, grains, fruits, and scraps. Often feed on discarded human food in cities.',
      size: '29-37 cm in length, weighing 238-380 grams',
      wingspan: '62-72 cm',
      conservationStatus: 'Least Concern (LC)',
      behavior:
          'Social birds often seen in flocks. Known for distinctive head-bobbing walk. Excellent flyers with strong homing instinct.',
      breeding:
          'Breed year-round in urban areas. Both parents incubate eggs and feed young with "crop milk".',
      callSound: 'Soft cooing sounds - "coo-roo-coo-coo"',
      interestingFacts: [
        'Pigeons can recognize themselves in mirrors, a sign of self-awareness',
        'They can detect magnetic fields and use the sun for navigation',
        'Carrier pigeons saved thousands of lives in WWI and WWII',
        'Can fly at speeds up to 97 km/h',
        'Have been domesticated for over 5,000 years',
      ],
    ),
    'eagle': BirdInfo(
      scientificName: 'Aquila chrysaetos',
      description:
          'The Golden Eagle is one of the most powerful and majestic raptors in the Northern Hemisphere. '
          'These magnificent birds are apex predators with incredible hunting prowess, sharp vision, and powerful talons. '
          'They symbolize strength and freedom in many cultures and are known for their impressive aerial displays.',
      habitat:
          'Mountains, hills, cliffs, and open country. Prefer remote, undisturbed areas.',
      diet:
          'Carnivorous - rabbits, hares, ground squirrels, marmots, and occasionally larger prey like foxes or young deer.',
      size: '66-102 cm in length, weighing 3-6.35 kg (females larger)',
      wingspan: '1.8-2.34 meters',
      conservationStatus: 'Least Concern (LC) - but protected in many regions',
      behavior:
          'Solitary or paired. Spectacular hunters using speed and agility. Build large nests (eyries) on cliffs.',
      breeding:
          'Monogamous pairs. 1-4 eggs per clutch. Both parents care for young. Nest sites used for decades.',
      callSound:
          'High-pitched yelping or chirping - surprisingly weak for such a large bird',
      interestingFacts: [
        'Can spot prey from over 3 km away',
        'Dive speeds can exceed 240 km/h',
        'Have been known to attack drones they perceive as threats',
        'Live 20-30 years in wild, up to 50 in captivity',
        'National bird of several countries including Mexico, Germany, and Austria',
      ],
    ),
    'dove': BirdInfo(
      scientificName: 'Streptopelia decaocto',
      description:
          'The Eurasian Collared-Dove is a graceful bird with a distinctive black collar marking. '
          'Originally from Asia, they have spread across Europe and North America remarkably quickly. '
          'These gentle birds are symbols of peace and love in many cultures.',
      habitat:
          'Urban and suburban areas, parks, gardens, farmland. Avoid dense forests.',
      diet:
          'Primarily seeds and grains. Also eat berries, shoots, and occasionally insects.',
      size: '31-33 cm in length, weighing 125-240 grams',
      wingspan: '47-55 cm',
      conservationStatus: 'Least Concern (LC)',
      behavior:
          'Often seen in pairs. Gentle and non-aggressive. Strong, direct flight pattern.',
      breeding:
          'Can breed year-round in favorable conditions. 2 white eggs per clutch, multiple broods per year.',
      callSound: 'Distinctive three-syllable cooing: "coo-COO-coo"',
      interestingFacts: [
        'Spread from Turkey to England in just 50 years',
        'Can produce up to 6 broods per year',
        'Symbol of peace, love, and the Holy Spirit in various cultures',
        'Form strong pair bonds that can last many years',
        'Male performs display flight with wing clapping',
      ],
    ),
    'flamingo': BirdInfo(
      scientificName: 'Phoenicopterus roseus',
      description:
          'The Greater Flamingo is one of the most recognizable and spectacular birds in the world. '
          'Famous for their vibrant pink plumage, long legs, and unique feeding behavior, flamingos are highly social birds. '
          'Their pink color comes from carotenoid pigments in their diet of algae and crustaceans.',
      habitat:
          'Shallow lakes, lagoons, and coastal areas with high salinity. Prefer alkaline or saline environments.',
      diet:
          'Filter feeders eating algae, diatoms, small crustaceans, and mollusks from water.',
      size: '110-150 cm in length, weighing 2-4 kg',
      wingspan: '140-165 cm',
      conservationStatus: 'Least Concern (LC)',
      behavior:
          'Highly social, living in colonies of thousands. Feed with head upside-down in water. Strong flyers.',
      breeding:
          'Colonial nesters. Build mud mound nests. Both parents incubate single egg and feed chick with crop milk.',
      callSound: 'Goose-like honking and grunting sounds',
      interestingFacts: [
        'Born gray or white, turn pink from their diet',
        'Can stand on one leg for hours without tiring',
        'Their knee-like joint is actually their ankle',
        'Can live 20-30 years in wild, over 50 in captivity',
        'Colonies can number in the millions',
        'Feed by pumping water through specialized beaks 20 times per second',
      ],
    ),
    'robin': BirdInfo(
      scientificName: 'Erithacus rubecula',
      description:
          'The European Robin is a beloved small bird known for its bright orange-red breast and friendly nature. '
          'Popular in gardens across Europe, robins are territorial and melodious singers. '
          'In British culture, they are strongly associated with Christmas and are considered a symbol of good luck.',
      habitat:
          'Gardens, woodlands, hedgerows, and parks. Often near human habitation.',
      diet:
          'Insects, worms, spiders, berries, and fruit. Will feed from bird tables.',
      size: '12.5-14 cm in length, weighing 16-22 grams',
      wingspan: '20-22 cm',
      conservationStatus: 'Least Concern (LC)',
      behavior:
          'Territorial and aggressive toward other robins. Confiding around humans. Beautiful song year-round.',
      breeding:
          '2-3 broods per year. 5-6 eggs per clutch. Nest in sheltered spots, even garden sheds.',
      callSound: 'Melodious warbling song. Sharp "tic-tic-tic" alarm call.',
      interestingFacts: [
        'Britain\'s unofficial national bird',
        'Males and females both have red breasts (unusual in birds)',
        'Can sing over 1000 notes per minute',
        'Highly territorial - will fight their own reflection',
        'Featured on UK Christmas cards since Victorian times',
      ],
    ),
    'sparrow': BirdInfo(
      scientificName: 'Passer domesticus',
      description:
          'The House Sparrow is one of the world\'s most widespread and familiar birds. '
          'Closely associated with human habitation for thousands of years, these adaptable birds thrive in urban environments. '
          'Despite their commonness, sparrow populations have declined in many areas.',
      habitat:
          'Urban and suburban areas, farms, and human settlements. Rarely found far from buildings.',
      diet:
          'Seeds, grains, insects, and food scraps. Feed young insects for protein.',
      size: '14-18 cm in length, weighing 24-39 grams',
      wingspan: '19-25 cm',
      conservationStatus:
          'Least Concern (LC) globally, but declining in Europe',
      behavior:
          'Highly social, often in flocks. Bold around humans. Males have black bibs.',
      breeding:
          '3-5 broods per year in favorable conditions. Nest in cavities, often in buildings.',
      callSound: 'Simple chirping and chattering sounds',
      interestingFacts: [
        'Found on every continent except Antarctica',
        'Introduced to Americas, Australia, and Africa by humans',
        'Can hop faster than they can walk',
        'Take dust baths to clean feathers',
        'Populations declining 60% in UK since 1970s',
      ],
    ),
    'hummingbird': BirdInfo(
      scientificName: 'Trochilidae family',
      description:
          'Hummingbirds are among the smallest and most remarkable birds on Earth. '
          'Known for their incredible flying abilities, including hovering and flying backwards, these tiny jewels can beat their wings up to 80 times per second. '
          'They have the highest metabolism of all animals and must consume half their body weight in nectar daily.',
      habitat:
          'Gardens, forests, meadows with abundant flowers. Found only in the Americas.',
      diet:
          'Nectar from flowers, tree sap, and small insects/spiders for protein.',
      size:
          '5-13 cm (smallest bird in the world is the Bee Hummingbird at 5cm)',
      wingspan: '8-11 cm',
      conservationStatus: 'Varies by species - some endangered',
      behavior:
          'Solitary and territorial. Incredible aerial agility. Heart beats 1200 times per minute.',
      breeding:
          'Tiny cup-shaped nests. Usually 2 pea-sized eggs. Female raises young alone.',
      callSound: 'High-pitched chirps and humming sound from wing beats',
      interestingFacts: [
        'Only birds that can fly backwards and upside down',
        'Must eat every 10-15 minutes',
        'Enter torpor (hibernation-like state) at night to conserve energy',
        'Can fly 500 miles non-stop across Gulf of Mexico',
        'Remember every flower they\'ve visited and when it refills',
      ],
    ),
    'peacock': BirdInfo(
      scientificName: 'Pavo cristatus',
      description:
          'The Indian Peafowl, commonly known as the Peacock (male), is renowned for having one of the most spectacular displays in the animal kingdom. '
          'The male\'s iridescent tail feathers with eye-spots can span up to 5 feet and are used in elaborate courtship dances. '
          'Native to South Asia, they\'re now found worldwide in parks and estates.',
      habitat:
          'Forests, farmland, parks, and gardens. Roost in trees at night.',
      diet:
          'Omnivorous - seeds, plants, insects, small reptiles, and even small mammals.',
      size: '100-115 cm (male with train up to 195 cm)',
      wingspan: '140-160 cm',
      conservationStatus: 'Least Concern (LC)',
      behavior:
          'Males display train in fan to attract females. Social in small groups. Ground feeders.',
      breeding:
          'Polygamous. Female builds nest on ground. 4-6 eggs per clutch.',
      callSound: 'Loud, high-pitched calls "may-AWE" especially before rain',
      interestingFacts: [
        'Train feathers aren\'t the tail - the real tail props them up',
        'Can have over 200 eye-spots in their train',
        'Females (peahens) choose males based on train quality',
        'National bird of India',
        'Rattles tail feathers to make sounds too low for humans to hear',
        'Can kill cobras and are kept for snake control',
      ],
    ),
  };
}

class BirdInfo {
  final String scientificName;
  final String description;
  final String habitat;
  final String diet;
  final String size;
  final String wingspan;
  final String conservationStatus;
  final String behavior;
  final String breeding;
  final String callSound;
  final List<String> interestingFacts;

  BirdInfo({
    required this.scientificName,
    required this.description,
    required this.habitat,
    required this.diet,
    required this.size,
    required this.wingspan,
    required this.conservationStatus,
    required this.behavior,
    required this.breeding,
    required this.callSound,
    required this.interestingFacts,
  });
}
