//
//  ViewController.m
//  pushNotificationTest
//
//  Created by Praveen Fernando on 2/23/26.
//

#import "ViewController.h"
#import "AppDelegate.h"

@interface ViewController ()

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    [self.test addTarget:self
                          action:@selector(handleButtonClick:)
                forControlEvents:UIControlEventTouchUpInside];
    
}

- (IBAction)handleButtonClick:(UIButton *)sender {
    NSLog(@"Button Clicked!");
    AppDelegate *appDelegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
//    [appDelegate scheduleLocalAlert];
    [self sendDataToServer];
}

- (void)sendDataToServer {
    // 1. Define your Server URL
    NSURL *url = [NSURL URLWithString:@"https://1c09-112-134-221-228.ngrok-free.app"];
    
    // 2. Create the Request Object
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    
    // 3. Set Headers (Important for Node.js/Express to parse JSON)
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    
    // 4. Create your Data Dictionary (Body)
    NSDictionary *jsonDict = @{
        @"fcmToken": @"praveent_ios",
        @"name": @"ios",
    };
    
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:jsonDict options:0 error:&error];
    
    if (!error) {
        [request setHTTPBody:jsonData];
        
        // 5. Create and Start the Data Task
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            
            if (error) {
                NSLog(@"Network Error: %@", error.localizedDescription);
                return;
            }
            
            // Parse Response from Node Server
            NSDictionary *responseDict = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            NSLog(@"Server Response: %@", responseDict);
        }];
        
        [dataTask resume]; // Start the request
    }
}

@end
