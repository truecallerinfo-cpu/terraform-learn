!/bin/bash
sudo yum update -y && yum install -y docker
sudo systemctl start docker
sudo usermod -aG docker ec2-user
until docker info >/dev/null 2>&1; do
sleep 2
done
docker run -d --name nginx --restart unless-stopped -p 8080:80 nginx