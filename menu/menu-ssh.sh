#!/bin/bash
NC='\033[0;37m' 
PURPLE='\033[0;34m' 
GREEN='\033[0;32m' 
RED='\033[0;31m'
BIWhite='\033[1;97m'  
red() { echo -e "\\033[31;1m${*}\\033[0m"; }

clear
function del(){
clear
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "\E[42;1;37m               MEMBER SSH                 \E[0m"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"      
echo "NO   USERNAME          EXP DATE          STATUS"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
# --- BARU: gawe list + nomer ---
declare -a LIST_USER=()
NO=0
while read expired
do
AKUN="$(echo $expired | cut -d: -f1)"
ID="$(echo $expired | grep -v nobody | cut -d: -f3)"
exp="$(chage -l $AKUN | grep "Account expires" | awk -F": " '{print $2}')"
status="$(passwd -S $AKUN | awk '{print $2}' )"
if [[ $ID -ge 1000 ]]; then
NO=$((NO+1))
LIST_USER[$NO]="$AKUN"
if [[ "$status" = "L" ]]; then
printf "%-4s %-17s %2s %-17s %2s \n" "$NO." "$AKUN" "$exp     " "LOCKED${NORMAL}"
else
printf "%-4s %-17s %2s %-17s %2s \n" "$NO." "$AKUN" "$exp     " "UNLOCKED${NORMAL}"
fi
fi
done < /etc/passwd
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "\E[42;1;37m                DELETE USER               \E[0m"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"  
echo ""
echo -e "Ketik Nomer / Nama user. Cth: 1 / arya"
read -p "Pilih Nomor / Username SSH to Delete : " Input

# --- BARU: nek input angka, ubah dadi jeneng ---
if [[ "$Input" =~ ^[0-9]+$ ]]; then
    if [[ -n "${LIST_USER[$Input]}" ]]; then
        Pengguna="${LIST_USER[$Input]}"
    else
        echo -e "Nomer $Input gak ono!"
        read -n 1 -s -r -p "Press any key to back on menu"
        menu-ssh
        return
    fi
else
    Pengguna="$Input"
fi

# PENGAMAN: ojo sampek hapus root / kosong
if [[ -z "$Pengguna" || "$Pengguna" == "root" || "$Pengguna" == "ubuntu" || "$Pengguna" == "nobody" ]]; then
    echo -e "Batal! Username gak boleh kosong / system."
    read -n 1 -s -r -p "Press any key to back on menu"
    menu-ssh
    return
fi

if getent passwd $Pengguna > /dev/null 2>&1; then
        echo -e "Menendang $Pengguna yang masih login..."
        # Tendang mung user iki tok, user liyo AMAN
        pkill -9 -u "$Pengguna" 2>/dev/null
        kill -9 $(ps -u "$Pengguna" -o pid=) 2>/dev/null
        sleep 1
        # Hapus paksa + home + bersihkan passwd/shadow
        userdel -f -r "$Pengguna" 2>/dev/null
        rm -rf "/home/$Pengguna" "/var/mail/$Pengguna"
        sed -i "/^$Pengguna:/d" /etc/passwd /etc/shadow /etc/group /etc/gshadow
        sed -i "/ $Pengguna /d; /^$Pengguna /d" /root/log-limit.txt 2>/dev/null
        # GAK USAH RESTART WS - ben user liyo gak melu pedot
        if ! getent passwd $Pengguna > /dev/null 2>&1; then
            echo -e "User $Pengguna was removed."
        else
            echo -e "Gagal hapus $Pengguna, coba manual."
        fi
else
        echo -e "Failure: User $Pengguna Not Exist."
fi

read -n 1 -s -r -p "Press any key to back on menu"
menu-ssh

}

function ceklim(){
clear
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "\E[42;1;37m          CEK USER MULTILOGIN      \E[0m"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
if [ -e "/root/log-limit.txt" ]; then
echo "User Who Violate The Maximum Limit";
echo "Time - Username - Number of Multilogin"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
cat /root/log-limit.txt
else
echo " No user has committed a violation"
echo " "
echo " or"
echo " "
echo " The user-limit script not been executed."
fi
echo " ";
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo " ";
read -n 1 -s -r -p "Press any key to back on menu"
menu

}
function member(){
clear
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "\E[42;1;37m               MEMBER SSH                 \E[0m"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"      
echo "USERNAME          EXP DATE          STATUS"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
while read expired
do
AKUN="$(echo $expired | cut -d: -f1)"
ID="$(echo $expired | grep -v nobody | cut -d: -f3)"
exp="$(chage -l $AKUN | grep "Account expires" | awk -F": " '{print $2}')"
status="$(passwd -S $AKUN | awk '{print $2}' )"
if [[ $ID -ge 1000 ]]; then
if [[ "$status" = "L" ]]; then
printf "%-17s %2s %-17s %2s \n" "$AKUN" "$exp     " "LOCKED${NORMAL}"
else
printf "%-17s %2s %-17s %2s \n" "$AKUN" "$exp     " "UNLOCKED${NORMAL}"
fi
fi
done < /etc/passwd
JUMLAH="$(awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd | wc -l)"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "Account number: $JUMLAH user"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
read -n 1 -s -r -p "Press any key to back on menu"
menu-ssh

}
function renewssh(){
clear
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "\E[42;1;37m               MEMBER SSH                 \E[0m"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "NO   USERNAME          EXP DATE          STATUS"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
# --- BARU: gawe list + nomer ---
declare -a LIST_USER=()
NO=0
while read expired
do
AKUN="$(echo $expired | cut -d: -f1)"
ID="$(echo $expired | grep -v nobody | cut -d: -f3)"
exp="$(chage -l $AKUN | grep "Account expires" | awk -F": " '{print $2}')"
status="$(passwd -S $AKUN | awk '{print $2}' )"
if [[ $ID -ge 1000 ]]; then
NO=$((NO+1))
LIST_USER[$NO]="$AKUN"
if [[ "$status" = "L" ]]; then
printf "%-4s %-17s %-20s %s \n" "$NO." "$AKUN" "$exp" "LOCKED"
else
printf "%-4s %-17s %-20s %s \n" "$NO." "$AKUN" "$exp" "UNLOCKED"
fi
fi
done < /etc/passwd
JUMLAH="$(awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd | wc -l)"
echo -e ""
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "\E[42;1;37m            Perpanjang  User              \E[0m"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo
echo -e "Ketik Nomer / Nama user. Cth: 2 / arya"
read -p "Pilih Nomor / Username : " Input
# --- BARU: nek input angka, ubah dadi jeneng ---
if [[ "$Input" =~ ^[0-9]+$ ]]; then
    if [[ -n "${LIST_USER[$Input]}" ]]; then
        User="${LIST_USER[$Input]}"
    else
        echo -e "Nomer $Input gak ono!"
        read -n 1 -s -r -p "Press any key to back on menu"
        menu-ssh
        return
    fi
else
    User="$Input"
fi
if id "$User" >/dev/null 2>&1; then
read -p "Day Extend : " Days
Today=`date +%s`
Days_Detailed=$(( $Days * 86400 ))
Expire_On=$(($Today + $Days_Detailed))
Expiration=$(date -d @$Expire_On +%Y-%m-%d)
Expiration_Display=$(date -d @$Expire_On '+%d %b %Y')
passwd -u $User 2>/dev/null
usermod -e $Expiration $User
rm -f /tmp/baned/$User /tmp/toleransi/$User
clear
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "\E[42;1;37m            Perpanjang  User              \E[0m"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e ""
echo -e " Username : $User"
echo -e " Days Added : $Days Days"
echo -e " Expires on :  $Expiration_Display"
echo -e ""
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
else
clear
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "\E[42;1;37m            Perpanjang  User              \E[0m"
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e ""
echo -e "   Username Doesnt Exist      "
echo -e ""
echo -e "${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
fi
read -n 1 -s -r -p "Press any key to back on menu"
menu-ssh
}
clear
echo -e "${PURPLE}┌─────────────────────────────────────────────────┐${NC}"
echo -e "${PURPLE} \E[42;1;37m                     SSH MENU                    ${PURPLE}│$NC"
echo -e "${PURPLE}└─────────────────────────────────────────────────┘${NC}"
echo -e "${PURPLE}┌───────────────────────────────────────────────┐${NC}"
echo -e "     ${GREEN}[1]${NC}  Create Ssh Account "
echo -e "     ${GREEN}[2]${NC}  Trial Ssh Acoount  "
echo -e "     ${GREEN}[3]${NC}  Delete Ssh Acoount  "
echo -e "     ${GREEN}[4]${NC}  Perpanjang Ssh Account  "
echo -e "     ${GREEN}[5]${NC}  Cek User Login "
echo -e "     ${GREEN}[6]${NC}  Cek User Multi Log "
echo -e "     ${GREEN}[7]${NC}  Auto Del User Exp  "
echo -e "     ${GREEN}[8]${NC}  Auto Kill User Ssh "
echo -e "     ${GREEN}[9]${NC}  Cek All Member Ssh "
echo -e "     ${GREEN}[10]${NC} Tendang User Multi"
#echo -e "     ${GREEN}[11]${NC} Cek User Udp Login"
echo -e " "
echo -e "     ${GREEN}[0]${NC} Back To Menu      "
echo -e "${PURPLE}└───────────────────────────────────────────────┘${NC}"
echo ""
read -p " Select menu : " opt
echo -e ""
case $opt in
1) clear ; create_ssh ;;
2) clear ; trialssh ;;
3) clear ; del ;;
4) clear ; renewssh ;;
5) clear ; cekssh ;;
6) clear ; ceklim ;;
7) clear ; autodel ;;
8) clear ; autokill ;;
9) clear ; member ;;
10) clear ; tendang ;;
0) clear ; menu ;;
*) echo -e "" ; echo "Press any key to back on menu" ; sleep 1 ; menu ;;
esac