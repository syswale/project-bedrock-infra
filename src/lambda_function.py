import json
import urllib3.parse

def lambda_handler(event, context):
    for record in event['Records']:
        bucket = record['s3']['bucket']['name']
        key = urllib3.parse.unquote_plus(record['s3']['object']['key'], encoding='utf-8')

        print(f"Image received: {key}")

    return {
        'statusCode': 200,
        'body': json.dumps('Image processing completed successfully!')
    }