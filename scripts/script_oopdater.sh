#!/bin/bash


#grep -lrP "(GlobalInfo\.)|(GameManager\.)|(AudioManager\.)|(Funky\.)|(Tester\.)"

# Text to append
TEXT="
var ctxt: Context
func initialize(context: Context = null):
	self.ctxt = context
"
echo "$TEXT"
# Loop through each .txt file in the directory
for FILE in $(grep -lrP "(GlobalInfo\.)|(GameManager\.)|(AudioManager\.)|(Funky\.)|(Tester\.)"); 
do
    if [ -f "$FILE" ]; then  # Ensure it's a file
        #echo "$TEXT" >> "$FILE"
        #sed -i "s/GlobalInfo\./ctxt\.global_info\./g" $FILE
        #sed -i "s/GameManager\./ctxt\.game_man\./g" $FILE
        #sed -i "s/AudioManager\./ctxt\.audio_man\./g" $FILE
        #sed -i "s/Funky\./ctxt\.Funky\./g" $FILE
        #sed -i "s/Tester\./ctxt\.tester\./g" $FILE
        #echo "Updated $FILE"
    fi
done

