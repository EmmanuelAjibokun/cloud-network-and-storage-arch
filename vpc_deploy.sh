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

echo Attaching Internet Gateway to VPC...
aws ec2 attach-internet-gateway --vpc-id $vpc --internet-gateway-id \
    $igw --vpc-id $vpc
    echo attached Internet Gateway $igw to VPC $vpc successfully.

echo Creating Route Table...
aws ec2 create-route-table --vpc-id $vpc >> $LOG_FILE
rtb=`grep RouteTableId $LOG_FILE | cut -d : -f2 | cut -c3-22`

echo Adding default route to Route Table $rtb...
aws ec2 create-route --route-table-id $rtb --destination-cidr-block 0.0.0.0/0 \
    --gateway-id $igw >> $LOG_FILE

echo Associating Public Subnet $publicSubnet with Route Table $rtb...
aws ec2 associate-route-table --subnet-id $publicSubnet --route-table-id $rtb >> $LOG_FILE

echo Associating Private Subnet $privateSubnet with Route Table $rtb...
aws ec2 associate-route-table --subnet-id $privateSubnet --route-table-id $rtb >> $LOG_FILE
echo Done. VPC $vpc with public subnet $publicSubnet and private subnet $privateSubnet created successfully.