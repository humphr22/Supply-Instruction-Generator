#!/bin/bash

# --- CONFIGURATION ---
CONFIG_FILE="$HOME/.supply_teacher_config"
ARCHIVE_DIR="$HOME/Documents/Supply_Archive"

setup_semester() {
    echo "--- Semester Setup Wizard ---"
    read -p "Enter your Room Number: " ROOM_NUMBER
    read -p "Tech Considerations (WiFi/Logins): " TECH_INFO
    read -p "Enter Emergency Exit Instructions: " EMERGENCY_EXIT
    read -p "Enter Washroom Policy: " WASHROOM_POLICY

    echo ""
    echo "--- Course Schedule Setup (Week 1) ---"
    for i in 1 2 3 4; do
        read -p "Period $i Course Code (or 'Prep'): " C_CODE
        eval "C$i=\"$C_CODE\""
        
        if [[ "$C_CODE" =~ [Pp]rep ]]; then
            eval "S$i=\"N/A\""; eval "I$i=\"none\""
        else
            read -p "   Reliable student for $C_CODE: " S_NAME; eval "S$i=\"$S_NAME\""
            read -p "   IEP/High-Needs notes for $C_CODE (or 'none'): " I_NOTE; eval "I$i=\"$I_NOTE\""
        fi
    done
    
    cat << EOF > "$CONFIG_FILE"
ROOM_NUMBER="$ROOM_NUMBER"
TECH_INFO="$TECH_INFO"
EMERGENCY_EXIT="$EMERGENCY_EXIT"
WASHROOM_POLICY="$WASHROOM_POLICY"
C1="$C1"; S1="$S1"; I1="$I1"
C2="$C2"; S2="$S2"; I2="$I2"
C3="$C3"; S3="$S3"; I3="$I3"
C4="$C4"; S4="$S4"; I4="$I4"
EOF
    echo "------------------------------"
    echo "Semester constants saved."
}

if [[ "$1" == "--update" ]] || [[ ! -f "$CONFIG_FILE" ]]; then
    setup_semester
else
    source "$CONFIG_FILE"
fi

echo "====================================================="
echo "   J Humphrey: Supply Instructions Generator"
echo "====================================================="

read -p "Date of absence: " ABSENCE_DATE
read -p "Week (1/2): " WEEK_NUM

if [ "$WEEK_NUM" == "1" ]; then
    P1_C="$C1"; P1_S="$S1"; P1_I="$I1"
    P2_C="$C2"; P2_S="$S2"; P2_I="$I2"
    P3_C="$C3"; P3_S="$S3"; P3_I="$I3"
    P4_C="$C4"; P4_S="$S4"; P4_I="$I4"
else
    P1_C="$C2"; P1_S="$S2"; P1_I="$I2"
    P2_C="$C1"; P2_S="$S1"; P2_I="$I1"
    P3_C="$C4"; P3_S="$S4"; P3_I="$I4"
    P4_C="$C3"; P4_S="$S3"; P4_I="$I3"
fi

format_class_info() {
    local student="$1"
    local iep="$2"
    local output=""
    if [[ "$student" != "N/A" && -n "$student" ]]; then
        output+="<br><small><strong>Reliable Student:</strong> $student</small>"
    fi
    local lower_iep=$(echo "$iep" | tr '[:upper:]' '[:lower:]')
    if [[ -n "$iep" && "$lower_iep" != "none" && "$lower_iep" != "no" ]]; then
        output+="<br><small style='color: #c0392b;'><strong>Note:</strong> $iep</small>"
    fi
    echo "$output"
}

# --- NEW SMART DEFAULT LOGIC ---
get_instruction() {
    local course_name="$1"
    local period_num="$2"
    local prompt_msg="P$period_num ($course_name) [ENTER for default]: "
    local user_input
    
    read -p "$prompt_msg" user_input
    
    if [[ -z "$user_input" ]]; then
        if [[ "$course_name" =~ [Pp]rep ]]; then
            echo "Prep period. Feel free to use my room in 2120 or the workroom in 2108."
        else
            echo "Students are to check Google Classroom for today's assignment."
        fi
    else
        echo "$user_input"
    fi
}

echo ""
INST1=$(get_instruction "$P1_C" "1")
INST2=$(get_instruction "$P2_C" "2")
INST3=$(get_instruction "$P3_C" "3")
INST4=$(get_instruction "$P4_C" "4")
read -p "Supervision [ENTER for none]: " SUP; SUP=${SUP:-"No duties today."}

# --- DOCUMENT GENERATION ---
FILE_BASE="J Humphrey - Supply Instructions - $ABSENCE_DATE"
TEMP_HTML="/tmp/supply_$$.html"

cat << EOF > "$TEMP_HTML"
<!DOCTYPE html>
<html>
<head>
    <style>
        body { font-family: sans-serif; line-height: 1.4; padding: 30px; color: #333; }
        .header { text-align: center; border-bottom: 3px solid #2c3e50; padding-bottom: 10px; margin-bottom: 10px; }
        .grid { display: flex; justify-content: space-between; font-weight: bold; margin-bottom: 10px; }
        .memo-box { background: #f4f7f6; border-left: 5px solid #2c3e50; padding: 10px; margin-bottom: 1-px; font-size: 0.9em; }
        table { width: 100%; border-collapse: collapse; margin-bottom: 10px; }
        th, td { border: 1px solid #ccc; padding: 10px; vertical-align: top; }
        th { background: #eee; width: 22%; font-size: 0.8em; text-transform: uppercase; }
        .transition { font-size: 0.8em; color: #666; text-align: center; background: #fafafa; padding: 4px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Supply Teacher Instructions - J Humphrey</h1>
    </div>
    <div class="grid">
        <span>Date: $ABSENCE_DATE</span>
        <span>Room: $ROOM_NUMBER</span>
        <span>Schedule: Week $WEEK_NUM</span>
    </div>
    <div class="memo-box">
        <strong>Essential Information:</strong><br>
        • <strong>Washroom:</strong> $WASHROOM_POLICY &nbsp;&bull;&nbsp; 
        <strong>Tech Considerations:</strong> $TECH_INFO<br>
        • <strong>Emergency Exit:</strong> $EMERGENCY_EXIT
    </div>
    <table>
        <tr><th>08:00 - 09:20<br>Period 1 + HR</th><td><strong>$P1_C</strong>$(format_class_info "$P1_S" "$P1_I")<br>$INST1</td></tr>
        <tr><td colspan="2" class="transition">5-minute transition</td></tr>
        <tr><th>09:25 - 10:40<br>Period 2</th><td><strong>$P2_C</strong>$(format_class_info "$P2_S" "$P2_I")<br>$INST2</td></tr>
        <tr><td colspan="2" class="transition">40-minute Lunch (10:40 - 11:20) &bull; 5-minute transition</td></tr>
        <tr><th>11:25 - 12:40<br>Period 3</th><td><strong>$P3_C</strong>$(format_class_info "$P3_S" "$P3_I")<br>$INST3</td></tr>
        <tr><td colspan="2" class="transition">5-minute transition</td></tr>
        <tr><th>12:45 - 02:00<br>Period 4</th><td><strong>$P4_C</strong>$(format_class_info "$P4_S" "$P4_I")<br>$INST4</td></tr>
    </table>
    <p><strong>Supervision/Duties:</strong> $SUP</p>
</body>
</html>
EOF

# Process and Archive
libreoffice --headless --convert-to odt "$TEMP_HTML" --outdir . > /dev/null 2>&1
mv "supply_$$.odt" "$FILE_BASE.odt"
rm "$TEMP_HTML"
xdg-open "$FILE_BASE.odt"
read -p "Save and Close LibreOffice, then press [Enter]..."
libreoffice --headless --convert-to pdf "$FILE_BASE.odt" --outdir . > /dev/null 2>&1
mkdir -p "$ARCHIVE_DIR"
mv "$FILE_BASE.odt" "$FILE_BASE.pdf" "$ARCHIVE_DIR/"
# Launch the Outlook Flatpak
$OUTLOOK_CMD > /dev/null 2>&1 &
echo "Done. Document archived at $ARCHIVE_DIR"
