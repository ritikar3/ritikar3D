from decimal import Decimal
import boto3,os

table=boto3.resource('dynamodb').Table(
    os.environ['GPS_TABLE']
)

def lambda_handler(event,context):
    table.put_item(
      Item={
        "UserID":event["userId"],
        "Latitude":Decimal(str(event["latitude"])),
        "Longitude":Decimal(str(event["longitude"]))
      }
    )

    return {
      "statusCode":200,
      "body":"Location Saved"
    }
