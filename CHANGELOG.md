# Changelog

What changed in each release of Goldwise, newest first. Work that hasn't
been released yet is listed under "Unreleased" in the copy of this file on
the `dev` branch.

## Unreleased

**New**

- **Goldwise's price beside another addon's, if you like.** Goldwise
  leaves its tooltip price off when Auctionator, Profession Atlas or the
  like already shows one. A new option shows it as well.
- **Kill values say how sure they are.** The figure is grey while it's a
  rough idea, then green, blue and purple as your kills of that creature
  mount up. A creature killed only once or twice shows what it dropped
  and no figure, and a guess from similar creatures needs plenty of their
  kills behind it before it's shown at all.
- **Somewhere to send ideas.** Share an idea, beside Report a problem on
  the About tab and at the foot of the options, or `/gw idea`, gives the
  address of a board for ideas and questions about any Flight Path Labs
  addon, ready to copy.

**Fixed**

- **Price history looked to start again.** When the game left out the
  realm's name, new prices were filed apart from the old ones, so charts
  and the Assets tab showed only a few days. Goldwise now remembers which
  world you're on, and puts the stray prices back with the rest at login.
  The same goes for records kept for each character, such as the Money
  tab's time spent.

## 0.6.0 (21 November 2026)

**New**

- **A Money tab in place of Purse and Profit.** One choice at the top
  (whose money, and this session, 7 days or 30 days), then three
  questions: are you making money, what's worth your time, and can you
  afford what's next.
- **What's worth your time.** Your play is split into what you were
  doing (killing a kind of creature somewhere, gathering, fishing,
  questing) with the time each took and what it brought in an hour. A
  second view shows each thing you traded: what it cost, what it brought
  in, and the profit.
- **Plainsight's nameplates** can show what a kill is worth, when
  Plainsight is installed.
- **The window remembers where you were:** it opens on the tab you last
  used, and the Money tab on the same character, period and view. It
  starts on your whole account over 30 days.

## 0.5.1 (20 November 2026)

**New**

- **A watch list.** Right-click any item in Goldwise and choose Watch
  its price, or type `/gw watch` and shift-click one. Watched items
  have their own list on the Assets tab, with their price and trend,
  whether you hold any or not.
- **What you paid, against what it would bring in.** On the Assets
  tab, something you bought says what you paid each and whether
  selling it now would make or lose money.

**Fixed**

- **An enemy's worth no longer counts lucky drops as usual ones.** A
  green that dropped once in a handful of kills was counted as if it
  dropped that often, so a few creatures looked worth several times
  the rest. Greens and better now count at the rate they drop from
  everything of that kind and level, at a typical green's price, and
  show as one line, "Any green or better", on the enemy's tooltip.
- **Recipe profits allow for the deposit** as well as the auction
  house's cut.
- **Characters aren't listed twice.** When the game gave the realm's
  name as blank just after logging in, a character's records were kept
  apart from their own, and "Whose money" showed them twice. Those
  records are put back together, and the realm's name is remembered.
- **`/gw watch` with a shift-clicked item watches it,** rather than
  opening its price history. The same for `/gw tree`.

- **The session tracker shows your listings on their own line.** What
  you have up for auction was added into "At auction", so the bags
  looked worth far more than they held. It's now "Listed at auction",
  under the bags' own figures.
- **The recipe card's resale lines fit.** The vendor's name ran off the
  end of the line; it's on the row's map pin instead.
- **The recipe card keeps to its own zone.** Left up while you moved
  on, it could swap in the next zone's recipes under the old zone's
  name, and kept that zone's own card from coming up.
- **Buyouts are named more reliably.** A buyout the game couldn't
  price as you clicked was kept as a bid with no item, and the item
  could be put down to some other coin instead. Only purchases you
  asked for are named now, and a bid that was really a buyout becomes
  one.
- **Prices paid at vendors** are only noted once the coin has gone, so
  a purchase that failed doesn't count.
- **Older sales say what they cost without a profit,** as the deposit
  handed back with them wasn't kept and the figure would have been too
  high.
- **The Profit chart fits a day at a time** until auction trades kept by
  the hour cover what it would show, so the auction line isn't empty
  for the weeks before 0.5.0.
- **Looting no longer fills Goldwise's diagnostic log.** Only what's out
  of the ordinary is noted, once a session, so a bug report keeps the
  rest of what it needs.

## 0.5.0 (14 November 2026)

**New**

- **Prices for other addons.** A small read-only `GoldwiseAPI` gives
  other addons the auction price Goldwise would show for an item, so
  Creel, the fishing log, can value catches without scanning the
  auction house itself. Other addons can also open Goldwise on an
  item's crafting tree or price history.
- **An Items tab, for finding anything.** Type part of a name, or
  shift-click an item into the box, and Goldwise lists what matches:
  what you carry first, then everything it has seen in your bags or at
  the auction house. Click one for its price history, or press its
  Crafting tree button. `/gw find` and a few words opens it from chat.
  To make that possible, Goldwise now remembers the names of items it
  has seen, for as long as it keeps their prices.
- **Right-click any item in Goldwise** for its crafting tree, its price
  history, or to link it in chat. It works on Assets, Profit's latest
  sales, Recipes, the plans on Prospects, the crafting tree's own rows
  and an item's page.
- **What an enemy is worth.** Point at a creature and its tooltip says
  roughly what one is worth to kill: its coin, its common drops with how
  often each falls and what it sells for, and what skinning it gives.
  Goldwise learns this from your own looting while you play alone, so
  it starts empty and fills in as you go. Until you've looted a few of
  something, it guesses from similar creatures and says so. An option
  puts a small coin and the figure above enemies' nameplates too; it
  starts switched off.
- **Recipes worth reselling, called out in town.** The recipe card
  that says a vendor nearby sells something you could learn now also
  points out recipes sold there that fetch a good deal more at auction
  than the vendor asks, whether or not you know them or have the
  profession. An option sets how much more counts, from a quarter more
  to triple, and the Prospects list of vendor recipes to resell goes by
  the same figure.
- **The Recipes tab in two columns.** Recipes to get, the ones you can
  use now first and closest to your skill, and potential sales, what's
  sold near you first and then by most profit. Each row has its own map
  pin for its vendor.
- **A log of your recipe resales.** Buy a recipe from a vendor that can
  be sold on, list it and sell it, and Goldwise keeps what it really
  cost, what it really sold for and the profit, deposits lost included.
  It's under Your resales on the Recipes tab.
- **Sort the Assets list** by sell value, by name, or by what Goldwise
  suggests doing with each thing. It remembers your choice.
- **The Profit chart fits what you've played.** Early on it shows the
  hours since your first coin, an hour at a time, and widens as your
  record grows until it shows the month a day at a time. A menu beside
  it picks a fixed span instead. Auction house trades are now kept by
  the hour for this, from this version on.
- **Sales say what they cost.** On the Profit tab, a sale of something
  you bought earlier, at auction or from a vendor, says what you paid
  and the profit left after it and the deposit.
- **What your bank would fetch.** While the bank is open, a strip over
  it says what your bank and the account bank would fetch, at auction
  and to vendors, and how many things in them are worth listing. It
  looks for the bank window of Bagnon and other bag addons too, and sits
  at the top of the screen when it can't find one. An option switches
  it off.

**Better**

- **The crafting tree knows all your characters' recipes.** It used to
  follow only the recipes of the character you're on, so a cloth
  robe your tailor alt makes had no tree on your main. Now each step
  says which of your characters can make it.
- **The session tracker can count your bank.** Tick Bank beside "Your
  bags, if sold" and it takes in your bank and the account bank as they
  were when you last had them open, so putting things in the bank no
  longer shows as a loss. It's off to begin with, and switching it
  doesn't restart the session.
- **The session tracker's "if sold" section is simpler.** It shows
  what your bags would fetch at auction and to vendors, and no longer
  the change since you started beside each, which read as a loss
  whenever you sold something. What you have up for auction now counts
  with your bags until it sells or its time runs out.
- **Goldwise's cards stay until you close them.** An option has them
  put themselves away after a while, as before. The recipe card has
  two sections, potential profit at auction and recipes you're
  missing, a map pin on each row for its own vendor, and a Don't show
  again button.
- **Alt-right-click always answers.** On an item none of your
  characters can make or use, it used to do nothing at all. It now
  opens the crafting tree page, which says so, and how Goldwise learns
  a recipe: open that profession's window once on the character who
  has it. The item's page always has its Crafting tree button too.

**Fixed**

- **Things bought at auction say what they were.** A purchase could be
  put on record as just "Bought at auction" when the game didn't have
  the auction's details to hand as you bought. It now takes the name
  the game gives once the purchase goes through.
- **The recipe card's map pins** were missing when it came up just
  after logging in, before Questie was ready.

## 0.4.1 (13 November 2026)

**New**

- **Dismiss a recipe from the recipe card.** Each recipe on the "for
  sale here" card has a small X beside it. Click it and Goldwise stops
  mentioning that recipe; the card closes up and shows the next one. The
  recipe stays on the Recipes tab. The options page lists what you've
  dismissed and has a button to bring them all back.
- **A session tracker.** A small panel to keep on screen while you play,
  put there with the new Session tracker button on the Goldwise window's
  title bar, `/gw session`, or the options. It leads with what this
  session has made or lost in coin. Under that, where the coin came from
  and went: looted, quest rewards, sold to vendors, auction sales, and on
  the other side repairs, vendors, training, flights and the rest. Then
  what your bags would fetch if sold, at auction and to vendors, each with
  how far it has moved since the session began. Your bags aren't in the
  total, so something bought from a vendor shows as spent; the cog on the
  panel can count them in, and switches each section on or off. The arrow
  starts the session again, say before a run, and the button beside it
  folds the panel to a single line with the total. Click a line to open
  your purse or this character's assets. Drag it where you like;
  right-click to lock it. A reload, or logging back in within a quarter
  of an hour, carries on the same session. The pin in its corner opens
  Places, and pointing at it names the nearest auction house, repairs,
  bank, flight master and inn.
- **Goldwise's cards can be moved.** Drag the card that tells you about a
  recipe for sale nearby, or any other, to wherever you'd like them to
  appear, and they'll come up there from then on. Right-click one to put
  it back. The options have a button that puts one out to place. A card
  no longer puts itself away while you're pointing at it.
- **A cog for the options.** The Goldwise window has a settings cog
  beside its close button.
- **Any one character, or the whole account.** Purse and Profit now show
  the character you're playing, with a button beside each tab's menu to
  switch both to any of your other characters or to the whole account.
  Each character's own figures start from this version, so they fill in
  as you play, and an empty one says so; the whole account keeps
  everything it had. If you've only ever played one character with
  Goldwise, what they earned, spent and sold before carries straight
  over. Across the account, the latest sales name the character who
  made them.

**Better**

- **Purse tells more kinds of money apart.** Coin you loot, quest
  rewards and repairs are now kept apart from everything else, so the
  "mostly ..." line under spending can say repairs rather than "repairs
  and supplies". Earlier days stay as they were recorded.
- **A note on what's new.** The first time you open Goldwise after an
  update, a short note beside the window says what's changed, once.
  `/gw news` brings it back.

**Fixed**

- **Recipes are named on the recipe card.** A recipe the game hadn't
  fetched yet showed as "Recipe". It now shows the name of what it
  teaches straight away, and the recipe's own name once the game has it.
  The Recipes tab does the same.
- **Deposits that come back no longer count as spent.** When something
  sells, the auction house hands its deposit back in the sale's letter.
  Goldwise counted that letter as sold and kept the deposit as spending,
  so the Profit tab showed deposits as a cost after they'd been repaid.
  Now a sale's deposit comes off the deposits, and "Sold at auction" is
  what sales made after the cut. The profit figure was right before and
  hasn't changed. Sales from before this version stay as they were
  recorded.
- **"Make room" counts only your ordinary bags.** Empty slots in a
  quiver, ammo pouch or herb bag were counted as room for loot, so the
  reminder could stay quiet with your bags all but full.
- **"What materials are worth" keeps up.** It changed only after a read
  of the whole market. Prices from a search, the feed or other players
  now show there too, within half a minute.
- **Sharing a price over 214,000 gold**, as a joke listing might be, no
  longer goes wrong.
- "1 minutes ago" now reads "2 minutes ago".

## 0.4.0 (12 November 2026)

**New**

- **The Purse chart can be cut finer.** A menu at the top of the tab
  sets how long a stretch each bar covers: a day, twelve hours, six, or
  one. Your choice is remembered.
- **Coin held, as a line.** The same menu swaps the bars for a line of
  what your characters held between them, stretch by stretch. It starts
  from this version: what you held before isn't on record.
- **An item's price within the day.** The price history page has a menu
  of its own: a point a day, as before, or every separate reading over
  the last week or the last two days. Prices that swing between morning
  and evening show up there. Goldwise keeps three times as many readings
  of each thing you hold as it did.
- **The verdict is on the tooltip.** Point at anything in your bags and
  Goldwise's line says Sell, Hold, Vendor or Keep, as the Assets tab
  would. It has a switch of its own in the options.
- **Auctionator's prices fill the gaps.** If you have Auctionator,
  Goldwise asks it, through the interface Auctionator offers other
  addons, for the last price of anything Goldwise has never priced
  itself: things Auctionator saw before Goldwise was installed, say.
  It's one price per item, so charts still fill in from your own visits,
  and the item's page says when a price is Auctionator's. Auctionator
  keeps one list for both factions, so its prices are only used for your
  own side's auction house, never over a price of Goldwise's own, and
  never passed on to other Goldwise players.
- **About lists the addons Goldwise works with**, and what it does
  differently beside each.
- **Point at the goblin in the corner of the window** and a tooltip says
  what Goldwise is, and which version you have.

**Better**

- **A day is now your day.** Goldwise counted days by the game's clock,
  which turns over in the middle of the afternoon in America and the
  middle of the morning in Australia. An evening's play and the next
  morning's landed on the same day, and the charts didn't move on. Days
  now run from midnight to midnight on your own clock, on every chart.
  Records from before the change sit a few hours out of place on their
  last day.
- **Every visit to the auction house counts, however short.** When
  Auctionator or Profession Atlas reads the market as you open the
  window, Goldwise reads along. It used to keep only the first 500
  prices unless that read ran to the end, so walking away after a few
  seconds left most of your things on their old price. It now keeps
  every page as it arrives. The same goes for Goldwise's own reads.
- **Fewer requests to the auction house when other addons are reading
  it.** When another addon asks for every auction, as Profession Atlas
  does, Goldwise now waits for that answer and uses it instead of reading
  the market itself at the same moment. If its own read is already under
  way when the list arrives, it stops. With Auctionator or Profession
  Atlas installed it also gives them a few seconds' head start on
  opening, so one read serves both.
- **Goldwise's tooltip lines say they're Goldwise's.** With several
  addons writing on the same tooltip, there was no telling which line
  was whose. Its line, the count your other characters hold, the
  crafting tree hint and the chart are now all marked with its name.
- **A price where the other addon has none.** Goldwise left tooltip
  prices to Auctionator whenever Auctionator was installed, so beside it
  there was often nothing of Goldwise's at all. It now asks whether
  Auctionator has a price for the item, and shows its own when it
  hasn't.
- **The tooltip chart appears after two days of prices**, not three.
- **Professions are recognised in any language.** They were matched by
  their English names, so on a German or French client Goldwise thought
  you had none. The rest of Goldwise is still in English.
- **A bid handed back is recognised in any language**, from the wording
  of the letter's subject, not only from the sender's English name.
- New releases reach Wago Addons as well as CurseForge.

**Fixed**

- **Roleplay-PvP worlds get a market of their own.** Their realm name
  ends in two words, and Goldwise read only the last, which filed their
  prices with the PvP worlds' and had the two swapping prices between
  players. If you play on one, your price history starts afresh under
  the right market.

## 0.3.3 (12 November 2026)

**New**

- **A Profit tab.** A line chart of what you came out ahead or behind by
  on each of the last 30 days, with the auction house on its own line.
  It can show the same days as a running total, or what you're worth:
  your coin and your goods across your characters, day by day. Above the
  chart is what you sold at auction and what you spent there on purchases
  and deposits; below it, your latest sales and purchases. Goldwise
  starts counting from this version: auction sales and purchases from
  before it aren't there.
- **A crafting tree for anything you can make.** Alt-right-click an item
  you can make, or make something from, to see the whole chain: what it
  takes, what those take, and what it goes into. Each step shows its
  auction price, what it costs to buy and what it costs to make. The page
  says what you'd clear by buying the materials, making it and selling
  it, and the price it has to fetch to cover them. Click a row to follow
  the chain. `/gw tree`, the Assets right-click menu and the price
  history page open it as well.
- **A Shortcuts page in the options.** Choose which click opens the
  crafting tree, and give it and the price history a key each, by
  pressing the key. The page warns you when the click or the key is
  already used for something else, and asks before taking a key over.

**Better**

- **Listing deposits are weighed as a risk, not a fee.** You get the
  deposit back when an auction sells and lose it when it doesn't, so
  Goldwise now asks whether the gain over a vendor is worth that stake,
  assuming one listing in three comes back unsold. Things with a decent
  margin that used to say "vendor" now say "sell".
- **What listing costs is measured, not assumed.** Goldwise used to take
  the deposit to be a flat 1 silver. It now asks the game each time you
  open the auction house, so it follows the minimum when Blizzard changes
  it (a drop to 1 copper has been announced), and it knows that things a
  vendor pays well for take a bigger deposit.
- **Places sends you to the trainer you need next.** A craft's trainers
  each teach one stretch of it, and the nearest tailor may be one you've
  outgrown. Places now picks the nearest who can take you further at
  your skill, and says so when it doesn't know of one. Trainers you
  visit are remembered one by one, with their titles.
- **Assets adds it all up.** A line under the list says what your things
  are worth at today's auction prices, on this character and across the
  account.
- **An item's page says more.** When its price rests on only a few
  listings, when you hold more of it than the whole market has listed,
  and what you last paid for it at auction against what it would clear
  today.
- **"What materials are worth" fills in as it goes.** The game has to be
  asked about each material, and answers slowly. The list used to show a
  page of "Looking it up..." while it waited. It now shows each kind as
  soon as it's ready, top to bottom, with a bar saying how far it has got,
  and gives up on anything the game never answers for.
- **Materials can be narrowed down.** A new menu on that page shows one
  kind at a time, with up to 30 of it, and the list keeps to what's within
  reach of your level unless you untick that.
- **Buying to sell shows its working.** Each line now has the vendor's
  price and the auction price beside the profit.
- **`/gw check` is a self-check.** It says whether the game offers what
  Goldwise needs, and what Goldwise has on record. Useful to send with a
  report.

## 0.3.2 (11 November 2026)

- Carries its CurseForge project ID, so addon managers can match an
  installed copy to the listing, and new releases reach CurseForge on
  their own.
- Nothing else in the addon has changed.

## 0.3.1 (11 November 2026)

- Packaged the way CurseForge, Wago and addon managers expect, so it can
  be installed and kept up to date from them once it's listed there.
- Published as an ordinary release. Most addon managers hide anything
  marked as a pre-release unless you ask for it, which would have hidden
  Goldwise from nearly everyone. It is still a beta: expect rough edges.
- Nothing in the addon itself has changed since 0.3.0-beta.

## 0.3.0-beta (11 November 2026)

The first public beta. It was built and tested on one faction of one
ruleset, on an English client, so expect rough edges and please
[say what you find](https://github.com/flightpathlabs/GoldWise/issues/new/choose).

**What's in it**

- **Assets.** Everything you hold across your characters and their banks,
  with what it's worth and one line on what to do with it: auction it,
  vendor it, keep it. Right-click anything to keep it off the list. The
  tools of your trades are kept without asking.
- **Prospects.** Say what you want to do and get a plan in order: gather
  near your level, turn what you have into something worth more, buy from
  vendors and sell at auction, or make the most of the zone you're in.
- **Purse.** What you earn and spend by day, and what's coming: training
  for your next levels, repairs, and which city trains you cheapest.
- **Places.** The nearest trainer and service of every kind, with a
  button that opens the map there.
- **Recipes.** The vendor recipes your professions haven't learned, and a
  card when one is for sale close by.
- **Price history.** A chart on item tooltips, and a full history for
  anything you point at. Bind a key to it, or type `/gw` and an item link.
- **At the auction house.** Goldwise reads prices while the window is
  open, shows how far along it is, and stands aside when you search.
- **In your bags and bank.** A gold rim on what's worth auctioning.
- **When something goes wrong.** `/gw report` gathers what a bug report
  needs into one box to copy.

**Good to know**

- Nothing needs setting up. Prices come from your own visits to the
  auction house, so the advice gets better the more you play.
- Goldwise never posts, buys or cancels anything for you.
- It steps back where another addon is already showing the same thing,
  and reads along with another addon's full scan instead of spending the
  account's cooldown on its own.
- Price history is kept for 90 days unless you choose otherwise in the
  settings.
