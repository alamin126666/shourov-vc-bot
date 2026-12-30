SHOUROV DADU VC BOT - DomCloud-e chalano
=========================================

KI KI LAGBE
-----------
- Termius app-e DomCloud server-e login
- Ei ZIP file-ta phone-e download kora

STEP 1: ZIP UPLOAD
------------------
Termius-e SFTP diye ZIP-ta server-er bots folder-e upload koro.
(Termius > SFTP > tomar Free VPS select koro > bots folder-e dhuko > upload)

STEP 2: TERMINAL-E COMMAND
--------------------------
Termius terminal-e ekta ekta kore dao:

    cd ~/bots
    unzip -o shourov-vc-bot-domcloud.zip
    cd shourov-vc-bot-domcloud
    bash install.sh

install.sh ekta ekta kore chaibe:
    BOT_TOKEN, OWNER_ID, API_ID, API_HASH, MONGODB_URI, DATA_KEY

Gopon gulo type korle screen-e dekha jabe na, voy nai, thik moto type kore Enter dao.

STEP 3: BOT START
-----------------
    bash start.sh

Panel-er link screen-e dekhabe. Telegram-e bot-e /start diye check koro.
Termius bondho korleo bot cholte thakbe (PM2 diye chole).

PROYOJONIO COMMAND
------------------
    bash start.sh      -> bot start
    bash stop.sh       -> bot bondho
    bash restart.sh    -> bot restart (panel link notun hobe)
    bash log.sh        -> bot-er log dekha

⚠️ SABDHAN - KHUB GURUTTOPURNO
-------------------------------
1. Bot-er onno sob copy (ager VPS, onno jayga) obosshoi OFF thakte hobe.
   Ek-i token diye duita bot cholle Telegram conflict error hobe, bot kaj korbe na.

2. Secret gulo (BOT_TOKEN, API_HASH, MONGODB_URI, DATA_KEY) sudhu Termius
   terminal-ei type korba. Chat-e, screenshot-e, kauke kokhono dio na.

3. DATA_KEY obosshoi ager tai dite hobe. Onno DATA_KEY dile purono MongoDB-te
   save kora account data ar pora jabe na, account gulo abar add korte hobe.

4. Eta free shared server. Server restart hole ba onek din bondho thakle bot
   nije nije start nao hote pare. Tokhon Termius-e login kore abar
   bash start.sh dilei hobe.

5. Kono error ashle log.sh diye log ber kore screenshot Muse-ke pathao
   (secret jeno screenshot-e na thake).
