CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS pets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category VARCHAR(32) NOT NULL CHECK (category IN ('dogs', 'cats', 'fish', 'birds', 'rodents', 'exotic')),
    breed_name VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    origin VARCHAR(100) NOT NULL,
    lifespan VARCHAR(50) NOT NULL,
    temperament VARCHAR(150) NOT NULL,
    image_url TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_pets_category ON pets(category);

-- ==========================================
-- SEED 36 PETS (6 CATEGORIES x 6 BREEDS)
-- ==========================================

INSERT INTO pets (category, breed_name, description, origin, lifespan, temperament, image_url) VALUES
-- 1. DOGS (6)
(
        'dogs',
        'Golden Retriever',
        'Intelligent, friendly, and devoted companion known for its lustrous golden coat.',
        'Scotland',
        '10-12 years',
        'Friendly, Intelligent, Devoted',
        'https://images.unsplash.com/photo-1552053831-71594a27632d?auto=format&fit=crop&w=800&q=80](https://images.unsplash.com/photo-1552053831-71594a27632d?auto=format&fit=crop&w=800&q=80'
    ),
(
        'dogs',
        'German Shepherd',
        'Courageous, confident, and smart working dog that excels at almost anything it is trained to do.',
        'Germany',
        '9-13 years',
        'Confident, Courageous, Smart',
        'https://images.unsplash.com/photo-1589941013453-ec89f33b5e95?auto=format&fit=crop&w=800&q=80'
    ),
(
        'dogs',
        'Poodle',
        'Smart, energetic water dogs with a curly, low-shedding coat.',
        'Germany',
        '10-18 years',
        'Energetic, Courageous, Smart',
        'https://images.unsplash.com/photo-1605244863941-3a3ed921c60d?q=80&w=2070&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D'
    ),
    (
        'dogs',
        'Poodle V2',
        'Smart, energetic water dogs with a curly, low-shedding coat.',
        'Germany',
        '10-18 years',
        'Energetic, Courageous, Smart',
        'https://images.unsplash.com/photo-1605244863941-3a3ed921c60d?q=80&w=2070&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D'
    ),
-- 2. CATS (6)
('cats', 'Maine Coon', 'Gentle giant of the cat world with a heavy shaggy coat and tufted ears.', 'United States', '12-15 years', 'Gentle, Friendly, Intelligent', 'https://images.unsplash.com/photo-1533738363-b7f9aef128ce?auto=format&fit=crop&w=800&q=80'),
('cats', 'Siamese', 'Sleek, vocal, and social feline famous for its striking blue almond-shaped eyes and color points.', 'Thailand', '15-20 years', 'Vocal, Affectionate, Social', 'https://images.unsplash.com/photo-1513245543132-31f507417b26?auto=format&fit=crop&w=800&q=80'),
('cats', 'Persian', 'Quiet, sweet-tempered cat prized for its long flowing coat and pansy-like face.', 'Iran (Persia)', '12-17 years', 'Quiet, Sweet, Docile', 'https://images.unsplash.com/photo-1573865526739-10659fec78a5?auto=format&fit=crop&w=800&q=80'),
('cats', 'Bengal', 'Athletic cat with a wild leopard-like rosette coat and an energetic, curious personality.', 'United States', '12-16 years', 'Energetic, Curious, Athletic', 'https://images.unsplash.com/photo-1592194996308-7b43878e84a6?auto=format&fit=crop&w=800&q=80'),
('cats', 'Ragdoll', 'Large, laid-back semi-longhair cat known for going limp with relaxation when picked up.', 'United States', '13-18 years', 'Docile, Placid, Affectionate', 'https://images.unsplash.com/photo-1543852786-1cf6624b9987?auto=format&fit=crop&w=800&q=80'),
('cats', 'Scottish Fold', 'Charming owl-like cat featuring unique forward-folded ears and a calm demeanor.', 'Scotland', '11-14 years', 'Calm, Loyal, Adaptable', 'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?auto=format&fit=crop&w=800&q=80'),

-- 3. FISH (6)
('fish', 'Betta Splendens', 'Jewel-bright Siamese fighting fish with dramatic flowing fins and bold personality.', 'Southeast Asia', '3-5 years', 'Territorial, Solitary, Active', 'https://images.unsplash.com/photo-1522069169874-c58ec4b76be5?auto=format&fit=crop&w=800&q=80'),
('fish', 'Ocellaris Clownfish', 'Vibrant orange and white marine fish that forms symbiotic bonds with sea anemones.', 'Indo-Pacific', '6-10 years', 'Peaceful, Hardy, Reef-Safe', 'https://images.unsplash.com/photo-1535591273668-578e31182c4f?auto=format&fit=crop&w=800&q=80'),
('fish', 'Fancy Goldfish', 'Classic coldwater ornamental fish with metallic scales and flowing double tails.', 'East Asia', '10-15 years', 'Social, Peaceful, Forager', 'https://images.unsplash.com/photo-1524704654690-b56c05c78a00?auto=format&fit=crop&w=800&q=80'),
(
    'fish', 
    'Blue Tang', 
    'Brilliant royal-blue reef fish with yellow tail accents that thrives in spacious marine tanks.', 
    'Indo-Pacific',
    '8-20 years', 
    'Active Swimmer, Semi-Aggressive', 
    'https://images.unsplash.com/photo-1701299762068-fa90e1234d45?q=80&w=2070&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D'),
('fish', 'Freshwater Angelfish', 'Graceful cichlid with triangular dorsal and anal fins suited for planted aquariums.', 'Amazon Basin', '10-12 years', 'Semi-Aggressive, Graceful', 'https://images.unsplash.com/photo-1518837695005-2083093ee35b?auto=format&fit=crop&w=800&q=80'),
(
    'fish', 
    'Nishikigoi (Koi)', 
    'Ornamental domesticated carp prized in outdoor ponds for intricate color patterns.', 
    'Japan', 
    '25-35 years', 
    'Calm, Friendly, Resilient', 
    'https://images.unsplash.com/photo-1619207524819-ca9a77b82020?q=80&w=987&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D'),

-- 4. BIRDS (6)
('birds', 'Scarlet Macaw', 'Large, striking tropical parrot with brilliant red, yellow, and blue plumage.', 'Central & South America', '40-50 years', 'Intelligent, Vocal, Social', 'https://images.unsplash.com/photo-1552728089-57bdde30beb3?auto=format&fit=crop&w=800&q=80'),
('birds', 'Cockatiel', 'Affectionate crested parrot famous for its cheerful whistling and orange cheek patches.', 'Australia', '15-25 years', 'Gentle, Whistling, Social', 'https://images.unsplash.com/photo-1522858547137-f1dcec554f55?auto=format&fit=crop&w=800&q=80'),
('birds', 'Budgerigar (Parakeet)', 'Small, playful seed-eating parrot capable of learning impressive vocabularies.', 'Australia', '5-10 years', 'Playful, Chatty, Flock-Oriented', 'https://images.unsplash.com/photo-1520808663317-647b476a81b9?auto=format&fit=crop&w=800&q=80'),
('birds', 'Atlantic Canary', 'Melodic finch bred for centuries for its vibrant yellow feathers and complex song.', 'Macaronesian Islands', '10-15 years', 'Melodic, Independent, Cheerful', 'https://images.unsplash.com/photo-1444464666168-49d633b86797?auto=format&fit=crop&w=800&q=80'),
('birds', 'Rosy-Faced Lovebird', 'Compact, inquisitive parrot known for forming deep lifelong bonds with its mate or owner.', 'Southwestern Africa', '10-15 years', 'Feisty, Affectionate, Curious', 'https://images.unsplash.com/photo-1549608276-5786777e6587?auto=format&fit=crop&w=800&q=80'),
('birds', 'Sulphur-Crested Cockatoo', 'Expressive white parrot with a dramatic yellow crest that thrives on close interaction.', 'Australia', '40-70 years', 'Cuddly, Loud, Highly Intelligent', 'https://images.unsplash.com/photo-1544923408-75c5cef46f14?auto=format&fit=crop&w=800&q=80'),

-- 5. RODENTS (6)
('rodents', 'Syrian Hamster', 'Golden-furred nocturnal rodent with expandable cheek pouches and a solitary nature.', 'Syria / Turkey', '2-3 years', 'Nocturnal, Solitary, Curious', 'https://images.unsplash.com/photo-1425082661705-1834bfd09dca?auto=format&fit=crop&w=800&q=80'),
('rodents', 'American Guinea Pig', 'Vocal, gentle cavy that greets owners with happy "wheeking" sounds.', 'Andes Mountains', '5-7 years', 'Docile, Social, Vocal', 'https://images.unsplash.com/photo-1548767797-d8c844163c4c?auto=format&fit=crop&w=800&q=80'),
('rodents', 'Long-Tailed Chinchilla', 'Crepuscular highland rodent possessing the densest, softest fur of any land mammal.', 'Andes Mountains', '10-15 years', 'Agile, Quiet, Shy', 'https://images.unsplash.com/photo-1585110396000-c9ffd4e4b308?auto=format&fit=crop&w=800&q=80'),
('rodents', 'Mongolian Gerbil', 'Diurnal desert burrowing rodent that loves tunneling and rarely bites.', 'Mongolia', '3-4 years', 'Active, Burrowing, Social', 'https://images.unsplash.com/photo-1612267168669-679c961c5b31?auto=format&fit=crop&w=800&q=80'),
('rodents', 'Fancy Rat', 'Remarkably intelligent and clean rodent capable of learning tricks and bonding with humans.', 'Worldwide', '2-3 years', 'Affectionate, Smart, Social', 'https://images.unsplash.com/photo-1584553421349-3557471bed79?auto=format&fit=crop&w=800&q=80'),
('rodents', 'Degu', 'Day-active Chilean rodent with a tufted tail and complex social vocalizations.', 'Chile', '6-8 years', 'Diurnal, Playful, Cooperative', 'https://images.unsplash.com/photo-1504450874802-0ba2bcd9b5ae?auto=format&fit=crop&w=800&q=80'),

-- 6. EXOTIC PETS (6)
(
    'exotic', 
    'Bearded Dragon', 
    'Calm, sun-loving Australian lizard known for its gentle demeanor and "arm-waving" gestures.', 
    'Australia', 
    '10-15 years', 
    'Docile, Diurnal, Observant', 
    'https://images.unsplash.com/photo-1619816128374-a6b4766ca92c?q=80&w=987&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D'),
('exotic', 'Veiled Chameleon', 'Arboreal lizard with independently rotating eyes, a prehensile tail, and color-shifting skin.', 'Yemen / Saudi Arabia', '5-8 years', 'Solitary, Calm, Observational', 'https://images.unsplash.com/photo-1540206395-68808572332f?auto=format&fit=crop&w=800&q=80'),
('exotic', 'Axolotl', 'Neotenic Mexican salamander with feathery external gills and regenerative abilities.', 'Lake Xochimilco, Mexico', '10-15 years', 'Aquatic, Peaceful, Nocturnal', 'https://images.unsplash.com/photo-1559253664-ca249d4608c6?auto=format&fit=crop&w=800&q=80'),
('exotic', 'African Pygmy Hedgehog', 'Spiny nocturnal insectivore that uncurls into a curious explorer once it trusts its handler.', 'Central & East Africa', '4-6 years', 'Nocturnal, Solitary, Inquisitive', 'https://images.unsplash.com/photo-1534567153574-2b12153a87f0?auto=format&fit=crop&w=800&q=80'),
('exotic', 'Sugar Glider', 'Tiny arboreal marsupial with gliding membranes that bonds closely in social colonies.', 'Australia / Indonesia', '10-12 years', 'Nocturnal, Social, Energetic', 'https://images.unsplash.com/photo-1564349683136-77e08dba1ef7?auto=format&fit=crop&w=800&q=80'),
('exotic', 'Red-Eared Slider', 'Semi-aquatic basking turtle identifiable by the crimson stripe behind its eyes.', 'Southern United States', '20-30 years', 'Basking, Active Swimmer, Alert', 'https://images.unsplash.com/photo-1437622368342-7a3d73a34c8f?auto=format&fit=crop&w=800&q=80');