#!/bin/sh

find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|chat.reviewbook.biz/info.html|support.delta.chat/c/webxdc/20|g'
find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|chat.reviewbook.biz/privacy.html|delta.chat/privacy|g'
find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|chat.reviewbook.biz|get.delta.chat|g'

find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|DeCell|Delta Chat|g'

find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|chat.reviewbook.biz/info.html|delta.chat/donate|g'
find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|chat.reviewbook.biz|get.delta.chat|g'

find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|DeCell-Version|Delta-Chat-Version|g'
find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|DeCell-Installation|Delta-Chat-Installation|g'

find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|DeCell|Delta Chat|g'

# don't revert the app name
sed -i 's|>Delta Chat<|>DeCell<|g' ./src/main/res/values/strings.xml
