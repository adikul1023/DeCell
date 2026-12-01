#!/bin/sh

find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|support.delta.chat/c/webxdc/20|chat.reviewbook.biz/info.html|g'
find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|delta.chat/privacy|chat.reviewbook.biz/privacy.html|g'
find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|get.delta.chat|chat.reviewbook.biz|g'
find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|Delta Chat|DeCell|g'
find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|دلتا چت|DeCell|g'
find ./src/main/assets/help/ -type f -name '*.html' | xargs sed -i 's|دلتاچت|DeCell|g'

find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|get.delta.chat|chat.reviewbook.biz|g'
find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|delta.chat/donate|chat.reviewbook.biz/info.html|g'
find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|Delta Chat|DeCell|g'
find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|Delta-Chat|DeCell|g'
find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|دلتا چت|DeCell|g'
find ./src/ -type f -name 'strings.xml' | xargs sed -i 's|❤️|💜|g'
