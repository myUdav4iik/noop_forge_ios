# Features

What the app can do in version 13.2, and on which device. "iPhone" also means iPad.

> The app is not made by WHOOP and is **not a medical device**. Every value is an estimate from published methods.
> Do not use it to find or treat an illness.

**Marks used here**

- *off* means the feature is switched off until you turn it on.
- *test* means the feature is experimental or a beta. It may be wrong or change.

## Contents

- [At a glance](#at-a-glance)
- [The three scores](#the-three-scores)
- [Today](#today)
- [Training](#training)
- [Nutrition](#nutrition)
- [Sleep](#sleep)
- [Health](#health)
- [Body and energy](#body-and-energy)
- [Goals](#goals)
- [Journal](#journal)
- [Coach](#coach)
- [Devices](#devices)
- [Widgets, Siri and Shortcuts](#widgets-siri-and-shortcuts)
- [Apple Watch](#apple-watch)
- [Mac](#mac)
- [Data in and out](#data-in-and-out)
- [Settings](#settings)

## At a glance

| Feature | iPhone | Mac | Watch |
|---|---|---|---|
| Recovery, Strain and Sleep scores | yes | yes | yes, from the iPhone |
| Today with tiles you arrange | yes | classic Today, four layouts | short overview |
| Sleep, naps, editing nights | yes | yes | |
| Alarm on the strap | yes | yes | smart alarm of its own |
| Recording workouts, plans, exercise library | yes | yes | recording and guided sessions |
| Food log and diet plan | yes | | quick entries |
| Body, weight and energy | yes | partly | |
| Stress and heart rhythm | yes | yes | |
| Breathing exercises | yes | yes | yes |
| ECG with a WHOOP MG *(test)* | yes | yes | |
| Journal, trends, what works for you | yes | yes | |
| AI coach *(off)* | yes | yes | |
| Widgets, Live Activities, Control Center | yes | | complications |
| Siri and Shortcuts | yes | three actions | shortcut complication |
| Apple Health | live connection | only from an export file | |

## The three scores

| Score | Answers | Range |
|---|---|---|
| **Recovery** | How recovered are you this morning? | 0 to 100 |
| **Strain** | How hard was the day for your heart? | 0 to 100, or 0 to 21 if you prefer |
| **Sleep** | How good was the night? | 0 to 100 |

- Recovery compares last night with your own usual. It needs some nights before the first value appears.
- The Sleep score is strict in this fork. If the app is not sure about a night, it says that the score is a rough estimate. You
  can also say how the night felt.
- In the code and the technical documents these scores are called Charge, Effort and Rest.
- Every score has a page with its history. Arrows and a calendar open any past day.
- **"How accurate is Forge?"** (Settings → About) shows how the methods did in tests.

How each score is calculated: [Analytics](ANALYTICS.md).

## Today

The first page. At the top are the three scores as rings, and below them are tiles.

- **Tiles.** Hold the rings to arrange them: add, remove, move, or make them wider. There are tiles for single values
  such as heart rate variability or weight, and larger cards such as last night, training load, goals, energy and
  nutrition.
- **What matters now.** One line under the rings names the most important thing, such as a plan that waits for an answer.
- **Advice for training.** Push, Steady, Easy or Rest today, with a target for Strain.
- **Timeline.** Workouts, walks, meals, drinks, weigh-ins and notes of the day in order.
- **Heart rate through the day.** Gaps in the recording stay visible. A tap opens the **Deep Timeline**, which goes
  down to single seconds.
- **Plus button.** Log a drink, food, mood, weight, medication, blood pressure, a workout and more from one place.
- **Status.** Say that you are ill, injured or on a break. Training advice then pauses.
- **Inbox.** The bell holds messages, letters from the coach and hints you put away.
- **Illness warning** *(off)*. Tells you when several values move away from your usual together. It is not a diagnosis.

**Look.** Settings → Appearance offers three landscapes (Alps, Coast, Meadow), a sky that follows the time of day,
drawn backgrounds (Clouds, Halftone, Cloudscape, Ocean, Dot wave) that move or stand still, your own photo, five colour
sets and four app icons.

## Training

### Record a workout

- About 107 sports. Outdoor sports record the route; indoor ones never ask for your location.
- Heart rate comes from the strap, the Apple Watch or a Bluetooth sensor.
- **While you train:** pace, zones, climbs, laps, and automatic pause if you want it.
- **Voice** *(off)* reads out distance, pace and heart rate.
- **Strap buzz** *(off)* when you leave your heart rate zone.
- **Intervals** with templates or your own steps.
- **Sensors:** power meter, cadence, speed and foot pod over Bluetooth.
- **Smart trainer** *(test)*: the app can hold a power after you press Start. Nobody has tried it with a real trainer
  yet.
- Distance counts only when the phone is sure that you move. It may show slightly too little, never too much.

### Strength

- 1,324 exercises with descriptions, plus your own. Search by name, muscle or equipment.
- Last time's numbers next to every set, rest timer, plate calculator, warm-up sets, supersets and circuits.
- Suggestions for more weight or more sets, which you can undo.
- Set done and rest timer on the Lock Screen and in the Dynamic Island.
- **Muscle map:** balance, tiredness and strength for each muscle.

### Plans

- A plan for strength, running and cycling together, with a free day every week.
- Ready-made strength plans, a walking plan, a running plan and plans for a race, triathlon or duathlon.
- **Race page:** expected finishing time, pacing, food and drink, a checklist and, if you agree, the weather.
- Planners ask what hurts and what to spare.
- Plans can be shared as a file or PDF.

### Look back

All workouts, training load, strength and cardio over time, personal bests, fitness tests and an estimated VO₂max.
**Detect activities** *(off, test)* finds walks and workouts you did not start and asks what they were.

**From other apps:** Hevy *(off)*, intervals.icu *(off)*, Strong, FitNotes, Liftosaur, OpenGym, and GPX, TCX or FIT files.

## Nutrition

*iPhone only.*

- **Food database** built in: the German Bundeslebensmittelschlüssel, plus your own foods. It works offline.
- **Branded products** *(off)*: search Open Food Facts online, or download the products of a country.
- **Ways to log:** search, scan a barcode, read a label with the camera, paste a list, repeat a meal, or enter only
  calories. With the coach you can also describe or photograph a meal.
- **Pots:** log a pot once and eat it in portions.
- **Day** shows what you ate and what is left. **History** shows the week, the nutrients and the diet plan.
- **Diet plan:** a goal, a pace and one of twelve ways of eating. It adjusts to your weight every week.
- **Ideas for today** from your own meals.
- You can hide weight and numbers.

[Food block format](FOOD_BLOCK_FORMAT.md) describes how another program can hand over a list of foods.

## Sleep

- **The night:** when you went to bed and woke up, the stages, how steady it was and what shaped it.
- **Sleep need and debt** from your own history.
- **Tonight:** a bedtime that fits your alarm.
- **Tomorrow's Recovery** as an estimate in the evening.
- **Body clock:** when you slept, and when your body wanted to.
- **Nights like this one:** after sixty days, compares a night with similar ones.
- **Free days:** how nights before free days differ from the others.
- **Correct it:** change the times, delete a night, add one the strap missed. The day is calculated again.

**Alarms.** The strap can wake you by buzzing, even when the app is closed. This does not work on every WHOOP 5.0 or MG.
Each weekday can have its own time. The iPhone app cannot play a loud alarm reliably, so keep a second alarm for
important mornings.

## Health

- **In range:** last night's heart rate variability, resting heart rate, blood oxygen, breathing and skin temperature,
  against your own usual.
- **Every value has a page** with its history and what it moves together with.
- **Stress:** the day hour by hour, with exercise left out.
- **Breathing:** 22 patterns. The strap buzzes the rhythm. You can also find the pace that suits you best.
- **Trends:** how you are developing, over weeks or years, in one sentence and one chart. Also as a PDF.
- **Compare** up to four values with each other.
- **Fitness Age and Vitality:** how your fitness compares with other people. Not a biological age.
- **Health records:** blood tests, blood pressure and other values by hand, from a CSV file or read from a PDF or photo
  on the device. The app never says whether a value is good or bad.
- **Report for an appointment** with the values you choose.
- **Cycle** *(off)*: phases, symptoms and likely fertile days. Not for contraception.
- **ECG** *(test)*: about 40 seconds with a WHOOP MG. Not checked for medical use.
- **Heart rhythm** *(off, test)*: a picture of the time between beats, with neutral words.

## Body and energy

- **Weight:** the trend behind the daily ups and downs, a forecast and dates you care about.
- **Body:** body fat and 15 measuring points, each with its source. Progress photos stay on the device.
- **Energy:** what you burned and ate. Three estimates of your daily burn stand side by side and are never mixed.
- **Your scale** can correct the burn after some weeks of complete days, but only if you agree.

## Goals

Daily, weekly, monthly and long-term goals for steps, sleep, training, distance, habits and more.

- Suggestions come from your own last weeks.
- You can pause a goal when you are ill or travelling, without losing your progress.
- Rest days are part of the plan.
- Streaks and badges can be switched off. They never reward losing weight.

## Journal

66 habits, each only once, with an amount and a time if you like. You can add your own.

- Yesterday's page comes up in the morning, partly filled in from your food log, workouts and Apple Health. Nothing
  counts until you confirm it.
- **What works:** which habits go together with better or worse days, and how sure that is.
- Questions from a WHOOP export are sorted into the same habits.

## Coach

*Off until you switch it on. It needs an account with an AI provider.*

An assistant that talks about your own data. It runs on OpenAI, your ChatGPT plan, Anthropic, Google Gemini,
OpenRouter or a compatible server of your own.

- **You choose what it may read,** in ten kinds of data or four simple levels.
- **It proposes, you decide.** Plans, goals, routines and diet changes wait for your yes.
- **Memory:** what you told it. You can see and delete every entry. On the iPhone it can also search by meaning, on the
  device.
- **Letters and reminders** in the morning and evening. Each has its own switch.
- **Patterns** *(off)*: looks through your history once a week and suggests a two-week experiment.
- Name, picture, tone and length of the answers are up to you.

What it sends: [Privacy](PRIVACY_SECURITY.md#11a-ai-coach). How it works: [Coach](fork/COACH.md).

## Devices

| Device | What you get |
|---|---|
| WHOOP 4.0 | Live heart rate, history, sleep, scores, buzz, alarm. No steps |
| WHOOP 5.0 and MG | The same, plus steps. The MG also records an ECG *(test)*. Some straps hold their history back; the app says so |
| Apple Watch, without a strap *(test)* | Heart rate, heart rate variability and sleep through Apple Health, with scores |
| Bluetooth heart rate belts, such as Polar, Wahoo or Garmin | Live heart rate and beats |
| Treadmill, bike, rower with Bluetooth | Values during a workout |
| Oura ring *(test)* | Sleep and heart rate. Taking over a ring cannot be undone |
| Amazfit, Zepp and Mi Band *(test)* | Live heart rate, as far as the device allows |
| Garmin watch *(test)* | Live heart rate, when the watch shares it |

- **Strap Health** says how the strap is doing and what to do about it.
- **Sync** runs about every 15 minutes while connected. The strap keeps about two weeks of data by itself.
- **Double tap** can mark a moment, run a Shortcut, tick off a set and more.
- **Share heart rate** with a gym machine, Zwift or a bike computer *(off)*.
- **Power saving** *(off)* for the strap's battery.
- **Restart** works for a 5.0 or MG. The app asks first.

More: [Device support](DEVICE_SUPPORT_ROADMAP.md).

## Widgets, Siri and Shortcuts

*iPhone.*

- **Widgets** for the scores, sleep, tonight, heart rate, stress, energy, nutrition, goals, weight, training, single
  values, the coach and quick logging. Many also fit on the Lock Screen.
- **Live Activities** for workouts, live heart rate and strap sync.
- **Control Center:** live heart rate and strap sync.
- **Siri and Shortcuts:** ask for your scores and goals, sync the strap, log coffee, water, mood, medication or food,
  rate a workout, set the strap alarm, make a backup, export a route.
- **Shortcuts Export** *(off)* writes strap data to a file that a Shortcut can pass on.

The Mac has three actions: buzz the strap, mark a moment, make a backup.

## Apple Watch

The Watch app shows what the iPhone calculated, and measures its own heart rate during a session.

- **Today:** the scores and the most important values.
- **Log:** quick entries.
- **Training:** cardio, guided sessions and strength. You can say a set aloud.
- **Breathe:** breathing exercises you feel on your wrist.
- Interval timer, a smart alarm, complications and the Smart Stack.

It is included only if you install the full app ([how](IOS.md)).

## Mac

The Mac app has a sidebar and the older design. It can connect to a strap by itself.

- **Menu bar:** heart rate, the three scores and last night's stages.
- **Four layouts for Today:** Liquid, Classic, Trends and Overview.
- **Lock the Mac** with a double tap, or when you take the strap off *(off)*.
- **Not on the Mac:** the food log, widgets, the Watch app and a live link to Apple Health.

A strap talks to one device at a time. To move data between a Mac and an iPhone, use a [backup](#data-in-and-out).

## Data in and out

**Import**

| From | What |
|---|---|
| WHOOP export | Recovery, sleep, workouts, journal |
| Apple Health | Live on the iPhone *(off)*, or from an export file |
| Oura, Fitbit, Garmin, Xiaomi and Mi Fitness exports | Sleep, heart rate, steps and more |
| GPX, TCX, FIT | Workouts |
| Hevy, Liftosaur, Strong, FitNotes, OpenGym | Strength training |
| Spreadsheet ([template](LIFT_LOG_PROGRAM_IMPORT.md)) | A training program |
| Nutrition CSV, for example from Cronometer | Calories and nutrients per day |
| Health records | CSV, PDF or photo |

**Export**

| As | What |
|---|---|
| Backup (`.noopbak`) | Everything except photos. It is not encrypted. You can restore it on an iPhone or a Mac |
| Automatic backup *(off)* | Daily into a folder you choose, when you open the app |
| Export everything | Readable files |
| CSV | In the format of a WHOOP export, or the raw sensor values |
| GPX or FIT | The route of a workout |
| Apple Health *(off)* | Each kind of data has its own switch |
| Your own server *(off, test)* | [Push protocol](PUSH_PROTOCOL.md) |

**Delete:** single entries, everything from one device, one import, or everything on the phone.

## Settings

Eighteen pages, with a search on the iPhone.

| Page | For |
|---|---|
| Project | Plan and known problems of NOOP Forge |
| Profile | Birth date, sex, height, weight, heart rate zones |
| Goals | Number of goals, rest days, steps |
| Strap, Strap Actions, Battery & Recording | Connection, buzz, double tap, power saving |
| Training | Units, equipment, rest timer, detection |
| Today & Trends, Appearance | Cards, landscapes, colours, icon |
| Notifications | Every message has its own switch |
| AI Coach | Provider, what it may read, letters |
| Siri & Shortcuts | Ready-made actions |
| Language & Units | Ten languages, units, start of the week |
| Calculations | When a day starts, how sleep is read, calculate again |
| Data & Backup | Import, export, storage, what leaves the device |
| Help & Diagnostics | Guides, strap log, Test Centre |
| Lab | Early features, all off |
| About | Version, updates, accuracy, credits |

**Lab** holds features that are not proven yet, such as a stress value against your own days, VO₂max from training,
strength in Strain, Day reserve, AgeLess and Daily rhythm.

**Test Centre** records extra details about one topic, so that a fault can be found.
