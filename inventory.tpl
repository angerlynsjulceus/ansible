[webservers]
%{ for ip in webserver_ips ~}
${ip}
%{ endfor ~}