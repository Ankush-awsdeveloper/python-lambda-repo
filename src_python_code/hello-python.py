#Code Coming Soon

def lambda_handler(event, context):
    message = 'Hello Python'
    print("this is the event -> {output}".format(output = event))
    return {
        "message": message
    }