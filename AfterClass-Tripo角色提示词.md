# 放学以后 · Tripo 角色制作单

本版沿用赵小满和周父。周远采用第一人称，成年和学生两版都可暂缓。建议先做李佳，她需要在小满的空座旁出现，能直接改善《换座》的情绪。第二位是班主任，再到小满妈妈。以下是制作建议，当前工程尚未装入这些新角色。

## 使用方式

每次复制一段完整提示词，单人单独生成。建议先看无动作的全身预览，确认脸型、手指、裤脚和鞋底，再决定是否继续精修。有角色原图时可用图生模型。用于统一校服时，小满的图只作衣服和色调参考，别把她的脸、红领巾和黄发卡套给其他人。

## 01　李佳 · Lijia.glb

出现在周一清晨。她一边收拾书包一边说话，对换座的事很熟悉。站到小满旁边时，轮廓要能一眼认出。

> Single full-body 3D game character, Li Jia, a 17-year-old Chinese schoolgirl in a small northern Chinese city in winter 2014. Average height and build, round cheeks, slightly uneven short bangs, a practical high ponytail with a dark green tie, straight eyebrows, attentive eyes, a friendly matter-of-fact expression. Plain powder-blue cotton shirt collar, roomy navy school tracksuit with a single faded ivory chest stripe and twin narrow ivory sleeve stripes, matching loose straight pants, scuffed white canvas shoes. Thin green thread tied around one wrist. No hair clips, no red scarf, no makeup, no visible writing. Quietly stylized realism, believable anatomy, matte worn fabric, soft muted colors, simple unified hair masses. Neutral symmetric relaxed A pose, arms slightly away from the torso, legs separated, fingers relaxed, empty hands, both soles visible, head to toe in frame. Single isolated figure on a neutral grey background, soft even lighting, no shadows baked into textures, no props, no base.

## 02　陈老师 · HomeroomTeacher.glb

《新同桌》《月考》《家长会那天》共用。她像一位有点疲惫、说话很轻的普通老师。恐怖感交给广播、排名和站位。

> One full-body game-ready character, a 43-year-old Chinese female high school homeroom teacher in a public school in 2014. Lean build, upright posture, straight dark chin-length bob tucked behind both ears, subtle grey at the temples, thin rectangular brown metal glasses, slightly tired eyes, neutral and patient expression. Muted russet button-front cardigan with ribbed cuffs over an off-white shirt, straight charcoal trousers, low black leather shoes. Slight chalk dust on one cuff. Authentic everyday clothing, restrained stylized realism, matte cotton and knit materials, desaturated earth tones, natural face proportions. Neutral A pose for rigging, hands open at the sides and clearly separated from the clothing, feet apart, empty hands. Single complete head-to-toe figure, evenly lit, plain neutral background, no book, no accessories in hands, no lettering, no ground plane, no dramatic lighting.

## 03　小满妈妈 · XiaomanMother.glb

出现在三班门口。她刚下班赶来，外套带一点旧厂区的生活痕迹。发型、外套轮廓和老师分开。

> Single full-body 3D game character, the 42-year-old mother of a Chinese teenage girl in a northern industrial town, winter 2014. Medium height, sturdy practical build, dark wavy hair pulled into a low bun, a few loose grey strands, softly angular face, faint resemblance to a daughter with almond-shaped eyes. A tired, worried expression with relaxed lips. Faded plum quilted winter jacket reaching the hips, dusty beige knit scarf tucked inside the collar, straight black trousers and sensible dark brown ankle boots. Slight pilling at the cuffs and wear along the pocket seams. Warm understated stylized realism, subtle skin detail, matte textiles, muted palette. Front-facing relaxed symmetric A pose suitable for skeletal rigging, empty hands slightly away from torso, feet apart, all fingers and shoes visible. Neutral background and even light. No handbag, no books, no text, no floor, no second character.

## 04　王杰 · WangJie.glb

班长，负责毕业照。日后台词可以从相机旁传来。三脚架和相机已经在 Blender 环境中做好。

> Single complete full-body character model of an 18-year-old Chinese male student in a public high school, graduation day in June 2016. Slightly lanky build, short crew cut, broad eyebrows, a natural amused expression. A clean but slightly wrinkled white summer school polo with a navy collar and two narrow blue sleeve bands, loose navy blue uniform pants with white piping, everyday grey tennis shoes. Modest stylized realism for a nostalgic Chinese school game, natural proportions, simple hair volumes, desaturated fabric, matte shoes. Neutral relaxed A pose, feet apart and both hands empty and fully visible. Entire body in frame, plain grey background, even lighting. No camera, no cap, no lettering, no stage, no base.

## 05　门卫 · Caretaker.glb

成年线序章与尾声共用。钥匙、手电筒以后按动作独立挂接。

> One isolated full-body 3D character for a quiet realistic narrative game. A 63-year-old Chinese school caretaker in a small industrial town in June 2026. Slightly stooped neck, lean build, close-cropped greying hair, sun-weathered face, faint smile lines. Thin washed blue work jacket with two square breast pockets, a pale grey undershirt, dark navy cotton trousers, faded black fabric slip-on shoes. Restrained natural colors, realistic human proportions and subtle wear, matte materials, ordinary and approachable. Neutral relaxed A pose for rigging, straight legs and separate feet, both hands empty away from the body. Plain grey background, full head-to-shoes view, even light, no text, no insignia, no tools, no floor.

## 交接

优先保留带材质的 GLB 原件和生成预览。可放入工程 `assets/incoming/`，建议使用标题中的英文文件名。暂时不用为所有人购买动作，也不用替换现有 GLB。先看角色比例和校服一致性，之后在 Blender 校正米制身高、骨骼、坐姿与材质，并在 Godot 接入具体章节。单独的静态 GLB 还不能直接使用小满的手部动作。
