#!/bin/bash
source /root/.bashrc



remote_user="xxxx"    # for ssh создание acme-chellenge файла
fdomain="yyyyy.ru"
# and_www_subdomain="False" # True - создастся так же www.${fdomain} 
and_www_subdomain="True"    # True - создастся так же www.${fdomain} 

nic_login="xxxxxx"         # чисто для того, что бы отобразить на экране - зайти туда и вставить серты
nic_pass="xxxxxxxxxxxxx"   # чисто для того, что бы отобразить на экране - зайти туда и вставить серты



# дальше параметры менять не нужно
prepared_file="auth-hook.sh"
certbot_dir="/etc/letsencrypt" # папка  куда складывтаься будут серты



SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd $SCRIPT_DIR

function adm.check_certificate() {
    openssl x509 -text -noout -in ${1}
}


function prepare_file() {
    prepared_file="${1}"

    cat > "${prepared_file}" <<-"EOF"
#!/bin/bash

ssh TEMPLATE_REMOTE_HOST "mkdir -p TEMPLATE_PATH"
echo "$CERTBOT_VALIDATION" | ssh TEMPLATE_REMOTE_HOST "cat > TEMPLATE_PATH/$CERTBOT_TOKEN"

EOF
}



prepare_file "${prepared_file}"
var_template_path="/home/${remote_user}/${fdomain}/docs/.well-known/acme-challenge"
var_teplate_remote_host="${remote_user}@ssh.${remote_user}.nichost.ru"


sed -s "s|TEMPLATE_PATH|${var_template_path}|g"               -i "${prepared_file}"
sed -s "s|TEMPLATE_REMOTE_HOST|${var_teplate_remote_host}|g"  -i "${prepared_file}"

chmod +x ${prepared_file}



# bash colors цвета color
clr_red='\033[0;31m'     # Red
clr_green='\033[0;32m'   # Green
clr_yellow='\033[0;33m'  # Yellow
clr_cyan='\033[0;36m'    # Cyan
clr_blue='\033[0;34m'    # Blue
clr_purple='\033[0;35m'  # Purple
clr_black='\033[0;30m'   # Black
clr_iblack='\033[0;90m'  # Black
clr_ired='\033[0;91m'    # Red
clr_igreen='\033[0;92m'  # Green
clr_iyellow='\033[0;93m' # Yellow
clr_iblue='\033[0;94m'   # Blue
clr_ipurple='\033[0;95m' # Purple
clr_icyan='\033[0;96m'   # Cyan
clr_iwhite='\033[0;97m'  # White
clr_white='\033[0;37m'   # White
clr_rest='\033[0;37m'    # White




if [[ $and_www_subdomain == "True" || $and_www_subdomain == "true" ]]; then
    exec 3>&1 4>&2

    outp=$({
    certbot certonly \
    --non-interactive \
    --logs-dir "${certbot_dir}" \
    --config-dir "${certbot_dir}" \
    --work-dir "${certbot_dir}" \
    --cert-name ${fdomain} \
    --force-renewal \
    --manual --preferred-challenges http \
    --manual-auth-hook ./${prepared_file} \
    --register-unsafely-without-email \
    --manual-public-ip-logging-ok \
    --agree-tos --email admin@${fdomain} \
    -d "${fdomain}" \
    -d "www.${fdomain}"
    } 2>&1 | tee >(cat >&3))

    ERR=$?
else
    exec 3>&1 4>&2

    outp=$({
    certbot certonly \
    --non-interactive \
    --logs-dir "${certbot_dir}" \
    --config-dir "${certbot_dir}" \
    --work-dir "${certbot_dir}" \
    --cert-name ${fdomain} \
    --force-renewal \
    --manual --preferred-challenges http \
    --manual-auth-hook ./${prepared_file} \
    --register-unsafely-without-email \
    --manual-public-ip-logging-ok \
    --agree-tos --email admin@${fdomain} \
    -d "${fdomain}"
    } 2>&1 | tee >(cat >&3))

    ERR=$?
fi


echo "Результат: ${outp}"
echo "OUTPUT: $output"

ERR=$?

if [[ $ERR -ne 0 ]]; then
    printf -e "${clr_yellow}Ошибка:${clr_rest}\n" >> errors.log
    echo $ERR
    echo -e "${clr_rest}"
    exit 1
else
    echo  -e "${clr_green}Ошибок не обнаружено при обновлении${clr_rest}"
fi



echo "# Сертификат файл:"
echo -e "${clr_green}"
cat /etc/letsencrypt/live/${fdomain}/fullchain.pem

echo -e "${clr_red}"
echo "# Приватный ключ сертификата:"

echo -e "${clr_green}"
cat /etc/letsencrypt/live/${fdomain}/privkey.pem


echo -e "${clr_yellow}"
echo "ГОТОВО. теперь тебе осталось скопировать вручную ДВА предыдущих сертификата и вставить их в л.к. на nic.ru:"
echo "Иди сюда и вставь эти сетрификаты:"
echo "https://www.nic.ru/hcp2/security/install_ssl/"
echo "nic.ru аккаунт-аккаунт"
echo "${nic_login}"
echo "nic.ru пасс:"
echo "${nic_pass}"
echo -e "${clr_rest}"

echo "Выше отображён сертификат, который действует ДО:"
echo -e "${clr_cyan}"
resp=$(adm.check_certificate /etc/letsencrypt/live/${fdomain}/fullchain.pem | grep 'Not After' | tr -s " ")
echo $resp
echo $resp
echo $resp
echo -e "${clr_green}"
echo "/etc/letsencrypt/live/${fdomain}/fullchain.pem"
echo "/etc/letsencrypt/live/${fdomain}/privkey.pem"
echo -e "${clr_rest}"
