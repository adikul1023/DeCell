#!/bin/sh

find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|chat.reviewbook.biz/info.html|support.delta.chat/c/webxdc/20|g'
find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|chat.reviewbook.biz/privacy.html|delta.chat/privacy|g'
find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|chat.reviewbook.biz|get.delta.chat|g'

find ./src/main/assets/help/fa -type f -name '*.html' | xargs sed -i 's|«DeCell»|«Delta Chat»|g'
find ./src/main/assets/help/fa -type f -name '*.html' | xargs sed -i 's|of DeCell developers|of Delta Chat developers|g'
find ./src/main/assets/help/fa -type f -name '*.html' | xargs sed -i 's|Older DeCell versions|Older Delta Chat versions|g'
find ./src/main/assets/help/fa -type f -name '*.html' | xargs sed -i 's|your DeCell contact|your Delta Chat contact|g'
find ./src/main/assets/help/fa -type f -name '*.html' | xargs sed -i 's|/ DeCell»|/ Delta Chat»|g'
find ./src/main/assets/help/fa -type f -name '*.html' | xargs sed -i 's|>DeCell V2<|>Delta Chat V2<|g'
find ./src/main/assets/help/fa -type f -name '*.html' | xargs sed -i 's|/ DeCell /|/ Delta Chat /|g'
find ./src/main/assets/help/fa -type f -name '*.html' | xargs sed -i 's|DeCell|دلتاچت|g'

find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|DeCell|Delta Chat|g'

find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|chat.reviewbook.biz/info.html|delta.chat/donate|g'
find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|chat.reviewbook.biz|get.delta.chat|g'

find ./src/main/res/values-fa -type f -name 'strings.xml' | xargs sed -i 's|DeCell|دلتا چت|g'
find ./src/main/res/values-bqi -type f -name 'strings.xml' | xargs sed -i 's|DeCell|دلتا چت|g'
find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|DeCell-Version|Delta-Chat-Version|g'
find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|DeCell-Installation|Delta-Chat-Installation|g'

find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|DeCell|Delta Chat|g'
find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|💜|❤️|g'

# don't revert the app name
sed -i 's|>Delta Chat<|>DeCell<|g' ./src/main/res/values/strings.xml
