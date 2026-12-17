#Code Coming Soon

def lambda_handler(event, context):
    message = 'Hello {} !!!'.format(event['key1'])
    print("this is the event -> ${output}".format(output = event))
    return {
        "message": message
    }