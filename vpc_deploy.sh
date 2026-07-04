NOW=$(date +"%F")
LOG_FILE="vpc_$NOW.log"

echo Creating VPC...
aws ec2 create-vpc --cidr-block 10.0.0.0/16 >> $LOG_FILE
vpc=`grep VpcId $LOG_FILE | cut -d : -f2 | cut -c3-14`
echo VPC $vpc created successfully.

# create private and public subnets
echo Creating Subnet 10.0.1.0/24...
aws ec2 create-subnet --vpc-id $vpc --cidr-block 10.0.1.0/24 \
    --availability-zone eu-west-1a >> $LOG_FILE

privateSubnet=`grep SubnetId $LOG_FILE | cut -d : -f2 | cut -c3-17`
echo Private Subnet $privateSubnet created successfully.

echo Creating Subnet 10.0.2.0/24...
aws ec2 create-subnet --vpc-id $vpc --cidr-block 10.0.2.0/24 \
    --availability-zone eu-west-1a >> $LOG_FILE

publicSubnet=`grep SubnetId $LOG_FILE | cut -d : -f2 | cut -c3-17`
echo Public Subnet $publicSubnet created successfully.

echo Creating Internet Gateway...
aws ec2 create-internet-gateway >> $LOG_FILE
igw=`grep InternetGatewayId $LOG_FILE | cut -d : -f2 | cut -c3-22`
echo Internet Gateway $igw created successfully.
