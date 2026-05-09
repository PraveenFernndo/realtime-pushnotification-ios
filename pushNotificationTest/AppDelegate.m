//
//  AppDelegate.m
//  pushNotificationTest
//
//  Created by Praveen Fernando on 2/23/26.
//

#import "AppDelegate.h"
#import <UserNotifications/UserNotifications.h>
#import <CallKit/CallKit.h>
#import <PushKit/PushKit.h>

@interface AppDelegate ()<CXProviderDelegate, UNUserNotificationCenterDelegate,PKPushRegistryDelegate>

@property (nonatomic, strong) CXProvider *provider;
@property (nonatomic, strong) PKPushRegistry *voipRegistry;

@end

@implementation AppDelegate


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Override point for customization after application launch.
    
    UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
        center.delegate = self; // Required to show alerts while app is open

        [center requestAuthorizationWithOptions:(UNAuthorizationOptionAlert | UNAuthorizationOptionSound | UNAuthorizationOptionBadge | UNAuthorizationOptionCriticalAlert)
                              completionHandler:^(BOOL granted, NSError * _Nullable error) {
            if (granted) {
                NSLog(@"Local notification permission granted.");
                dispatch_async(dispatch_get_main_queue(), ^{
                            [[UIApplication sharedApplication] registerForRemoteNotifications];
                        });
            }
        }];
    
    
        PKPushRegistry *voipRegistry = [[PKPushRegistry alloc] initWithQueue:dispatch_get_main_queue()];
        voipRegistry.delegate = self;
        voipRegistry.desiredPushTypes = [NSSet setWithObject:PKPushTypeVoIP];
    
    
    return YES;
}

- (void)providerDidReset:(CXProvider *)provider {
    /* Handle provider reset here.
       Usually, this means stopping any active calls and
       cleaning up your audio engine.
    */
    NSLog(@"CallKit Provider was reset.");
}

//- (void)pushRegistry:(PKPushRegistry *)registry didUpdatePushCredentials:(PKPushCredentials *)pushCredentials forType:(PKPushType)type {
//        
//        NSData *tokenData = pushCredentials.token;
//    
//        // 2. Convert NSData to a clean Hex String
//        const unsigned char *dataBuffer = (const unsigned char *)[tokenData bytes];
//        NSUInteger dataLength = [tokenData length];
//        NSMutableString *hexString = [NSMutableString stringWithCapacity:(dataLength * 2)];
//    
//        for (int i = 0; i < dataLength; ++i) {
//            // %02x formats the byte as a 2-character hex string
//            [hexString appendFormat:@"%02x", (unsigned int)dataBuffer[i]];
//        }
//    
//        // 3. Now it is a clean NSString you can send to your server
//        NSString *finalToken = [hexString copy];
//    
//        NSLog(@"Clean VoIP Token: %@", finalToken);
//}
//
//CXProvider *provider=nil;
//NSUUID *uuid =nil;
//
//- (void)pushRegistry:(PKPushRegistry *)registry didReceiveIncomingPushWithPayload:(PKPushPayload *)payload forType:(PKPushType)type withCompletionHandler:(void (^)(void))completion {
//    
//    NSLog(@"Received Push Notification");
//    // 1. Extract info from payload (e.g., caller name, UUID)
//    NSDictionary *userInfo = payload.dictionaryPayload;
//    uuid = [[NSUUID alloc] initWithUUIDString:userInfo[@"uuid"]];
//    NSString *handle = userInfo[@"callerName"];
//    
//    // 2. Configure CallKit
//    CXCallUpdate *update = [[CXCallUpdate alloc] init];
//    update.remoteHandle = [[CXHandle alloc] initWithType:CXHandleTypeGeneric value:handle];
//    
//    // 3. Report to System
//    // Get the app name from the Info.plist
//    NSString *appName = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleDisplayName"];
//    
//    // Fallback to CFBundleName if Display Name isn't set
//    if (!appName) {
//        appName = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleName"];
//    }
//    // Initialize with the dynamic name
//    CXProviderConfiguration *config = [[CXProviderConfiguration alloc] initWithLocalizedName:appName];
//    config.ringtoneSound = @"alarm_high.wav";
//    provider = [[CXProvider alloc] initWithConfiguration:config];
//    
//    // 2. SAFETY CHECK: If the server sent a bad string, generate a random one
//    // so the user still gets the call and the app doesn't crash.
//    if (!uuid) {
//        NSLog(@"Warning: Invalid UUID received from server. Generating fallback.");
//        uuid = [NSUUID UUID];
//    }
//    
//    // 3. Now it is safe to report to CallKit
//    [provider reportNewIncomingCallWithUUID:uuid update:update completion:^(NSError * _Nullable error) {
//        if (error == nil) {
//            // Call UI is now showing
//        }
//        // 4. MUST call the completion handler
//        completion();
//    }];
//    
//}

- (void)pushRegistry:(PKPushRegistry *)registry didUpdatePushCredentials:(PKPushCredentials *)credentials forType:(PKPushType)type {
    
    // Now 'token' will be recognized
    NSData *pushToken = credentials.token;
    
    // Convert to hex string for your server
    const unsigned char *dataBuffer = (const unsigned char *)pushToken.bytes;
    NSMutableString *tokenString = [NSMutableString stringWithCapacity:(pushToken.length * 2)];
    for (NSInteger i = 0; i < pushToken.length; i++) {
        [tokenString appendFormat:@"%02x", dataBuffer[i]];
    }
    
    NSLog(@"Your VoIP Token: %@", tokenString);
}

//- (void)pushRegistry:(PKPushRegistry *)registry didReceiveIncomingPushWithPayload:(PKPushPayload *)payload forType:(PKPushType)type withCompletionHandler:(void (^)(void))completion {
//    
//    NSDictionary *userInfo = payload.dictionaryPayload;
//    NSLog(@"received");
//    // 1. Setup the Banner Content
//    UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
//    content.title = userInfo[@"callerName"];
//    content.body = userInfo[@"callerName"];
//    NSLog(@"received");
//    NSLog(content.title);
//    // Set your custom sound for the banner
//    content.sound = [UNNotificationSound soundNamed:@"alarm_high.wav"];
//    // 2. Trigger the Banner immediately
//    UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:userInfo[@"uuid"] ?: [[NSUUID UUID] UUIDString]
//                                                                         content:content
//                                                                         trigger:nil];
//    
//        UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
//            center.delegate = self;
//    
//            [center requestAuthorizationWithOptions:(UNAuthorizationOptionAlert | UNAuthorizationOptionSound | UNAuthorizationOptionBadge)
//                                  completionHandler:^(BOOL granted, NSError * _Nullable error) {
//                if (granted) {
//                    NSLog(@"Local notification permission granted.");
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                                [[UIApplication sharedApplication] registerForRemoteNotifications];
//                            });
//                }
//            }];
//    
//    [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request withCompletionHandler:nil];
//
//    // 3. MANDATORY CALLKIT REPORT (Apple Requirement for VoIP Pushes)
//    // If you don't want the full screen, you have to report it and then end it,
//    // OR just use Standard APNs (Option 1).
//    
//    NSUUID *reportUUID = [[NSUUID alloc] initWithUUIDString:userInfo[@"uuid"]] ?: [NSUUID UUID];
//    CXCallUpdate *update = [[CXCallUpdate alloc] init];
//    update.remoteHandle = [[CXHandle alloc] initWithType:CXHandleTypeGeneric value:userInfo[@"callerName"]];
//    
//    [self.provider reportNewIncomingCallWithUUID:reportUUID update:update completion:^(NSError * _Nullable error) {
//        // To only show the banner and NOT the call screen,
//        // you would normally have to answer or end the call here,
//        // but this is why Standard APNs is better for banners.
//        completion();
//    }];
//}





//methods to answer and decline the call

//- (void)provider:(CXProvider *)provider performAnswerCallAction:(CXAnswerCallAction *)action {
//    // 1. Configure your audio session (WebRTC, SIP, etc.)
//    // [myVoipEngine startAudio];
//
//    // 2. Present your custom View Controller
//    dispatch_async(dispatch_get_main_queue(), ^{
//        UIStoryboard *sb = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
//        UIViewController *callVC = [sb instantiateViewControllerWithIdentifier:@"InCallViewController"];
//        
//        // Present it on top of everything
//        UIViewController *rootVC = self.window.rootViewController;
//        [rootVC presentViewController:callVC animated:YES completion:nil];
//        
//        [self terminateCallWithUUID];
//    });
//
//    // 3. Tell the system the action is fulfilled
//    [action fulfill];
//}
//
//- (void)provider:(CXProvider *)provider performEndCallAction:(CXEndCallAction *)action {
//    [self terminateCallWithUUID];
//    NSLog(@"System confirmed call is ended.");
//    [action fulfill];
//}

//- (void)terminateCallWithUUID{
//    CXEndCallAction *endAction = [[CXEndCallAction alloc] initWithCallUUID:uuid];
//    CXTransaction *transaction = [[CXTransaction alloc] initWithAction:endAction];
//    
//    CXCallController *callController = [[CXCallController alloc] init];
//    [callController requestTransaction:transaction completion:^(NSError * _Nullable error) {
//        if (error) {
//            NSLog(@"Error ending call: %@", error.localizedDescription);
//        } else {
//            NSLog(@"Call ended successfully.");
//        }
//    }];
//}


































- (void)scheduleLocalAlert {
    NSLog(@"calling this");
    UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
    content.title = @"Local Alert";
    content.body = @"This was triggered locally without APNs!";
    content.sound = [UNNotificationSound defaultSound];

    // Use 0.1 for an "instant" feel
    UNTimeIntervalNotificationTrigger *trigger = [UNTimeIntervalNotificationTrigger
                                                  triggerWithTimeInterval:0.1
                                                  repeats:NO];

    UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:@"LocalOnlyAlert"
                                                                         content:content
                                                                         trigger:trigger];

    [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request
                                                           withCompletionHandler:nil];
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center
       willPresentNotification:(UNNotification *)notification
         withCompletionHandler:(void (^)(UNNotificationPresentationOptions options))completionHandler {
    
    // This forces the banner and sound to appear even when the app is open
    completionHandler(UNNotificationPresentationOptionBanner | UNNotificationPresentationOptionSound);
}





- (void)sendDataToServer:(NSString *)token {
    // 1. Define your Server URL
    NSURL *url = [NSURL URLWithString:@"https://1c09-112-134-221-228.ngrok-free.app/appToken"];
    
    // 2. Create the Request Object
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    
    // 3. Set Headers (Important for Node.js/Express to parse JSON)
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    
    // 4. Create your Data Dictionary (Body)
    NSDictionary *jsonDict = @{
        @"appToken": token,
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

#pragma mark - PushKit & CallKit

//- (void)pushRegistry:(PKPushRegistry *)registry didUpdatePushCredentials:(PKPushCredentials *)credentials forType:(PKPushType)type {
//    
//    // 1. Access the raw data
//    NSData *tokenData = credentials.token;
//    
//    // 2. Convert NSData to a clean Hex String
//    const unsigned char *dataBuffer = (const unsigned char *)[tokenData bytes];
//    NSUInteger dataLength = [tokenData length];
//    NSMutableString *hexString = [NSMutableString stringWithCapacity:(dataLength * 2)];
//    
//    for (int i = 0; i < dataLength; ++i) {
//        // %02x formats the byte as a 2-character hex string
//        [hexString appendFormat:@"%02x", (unsigned int)dataBuffer[i]];
//    }
//    
//    // 3. Now it is a clean NSString you can send to your server
//    NSString *finalToken = [hexString copy];
//    
//    NSLog(@"Clean VoIP Token: %@", finalToken);
//    
//    // 4. Send the string to your method
//    
//}

//- (void)pushRegistry:(PKPushRegistry *)registry didReceiveIncomingPushWithPayload:(PKPushPayload *)payload forType:(PKPushType)type completionHandler:(void (^)(void))completion {
//    
//    [self scheduleLocalAlert];
//    
//    NSLog(@"🔴 VoIP Push Received: %@", payload.dictionaryPayload);
//
//    NSUUID *uuid = [NSUUID UUID];
//    CXCallUpdate *update = [[CXCallUpdate alloc] init];
//    update.remoteHandle = [[CXHandle alloc] initWithType:CXHandleTypeGeneric value:@"Baby Room Alert"];
//    update.hasVideo = YES;
//
//    [self.provider reportNewIncomingCallWithUUID:uuid update:update completion:^(NSError * _Nullable error) {
//        if (error) {
//            NSLog(@"❌ CallKit Error: %@", error.localizedDescription);
//        }
//        
//        // 4. IMPORTANT: Call completion() only AFTER reporting to CallKit
//        if (completion) {
//            completion();
//        }
//    }];
//}


// This delegate method fires when the user "Answers" or interacts
//- (void)provider:(CXProvider *)provider performAnswerCallAction:(CXAnswerCallAction *)action {
//    // 1. Tell React Native to show the Monitoring Screen
//    // [self.bridge.eventDispatcher sendAppEventWithName:@"onCallAccepted" body:@{}];
////    NSLog(@"task fulfill", "task fulfill");
//    // 2. Fulfill the action to stop the ringing
//    [self scheduleLocalAlert];
//    [action fulfill];
//}
//
//- (void)providerDidReset:(CXProvider *)provider {
//    // Clean up
//}




- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {
    const unsigned char *dataBuffer = (const unsigned char *)deviceToken.bytes;
    NSUInteger dataLength = deviceToken.length;
    NSMutableString *hexString = [NSMutableString stringWithCapacity:(dataLength * 2)];
    for (int i = 0; i < dataLength; ++i) {
        [hexString appendFormat:@"%02x", dataBuffer[i]];
    }
    
    // Note: This is the standard APNs token (not VoIP). Keep separate from VoIP token.
    NSLog(@"APNs Device Token: %@", hexString);
    [self sendDataToServer:hexString];
}

// Handle failure (e.g., no internet or wrong certificates)
- (void)application:(UIApplication *)application didFailToRegisterForRemoteNotificationsWithError:(NSError *)error {
    NSLog(@"Failed to register: %@", error.localizedDescription);
}


#pragma mark - UISceneSession lifecycle


- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options {
    // Called when a new scene session is being created.
    // Use this method to select a configuration to create the new scene with.
    return [[UISceneConfiguration alloc] initWithName:@"Default Configuration" sessionRole:connectingSceneSession.role];
}


- (void)application:(UIApplication *)application didDiscardSceneSessions:(NSSet<UISceneSession *> *)sceneSessions {
    // Called when the user discards a scene session.
    // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
    // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
}


#pragma mark - Core Data stack

@synthesize persistentContainer = _persistentContainer;

- (NSPersistentContainer *)persistentContainer {
    // The persistent container for the application. This implementation creates and returns a container, having loaded the store for the application to it.
    @synchronized (self) {
        if (_persistentContainer == nil) {
            _persistentContainer = [[NSPersistentContainer alloc] initWithName:@"pushNotificationTest"];
            [_persistentContainer loadPersistentStoresWithCompletionHandler:^(NSPersistentStoreDescription *storeDescription, NSError *error) {
                if (error != nil) {
                    // Replace this implementation with code to handle the error appropriately.
                    // abort() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                    
                    /*
                     Typical reasons for an error here include:
                     * The parent directory does not exist, cannot be created, or disallows writing.
                     * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                     * The device is out of space.
                     * The store could not be migrated to the current model version.
                     Check the error message to determine what the actual problem was.
                    */
                    NSLog(@"Unresolved error %@, %@", error, error.userInfo);
                    abort();
                }
            }];
        }
    }
    
    return _persistentContainer;
}

#pragma mark - Core Data Saving support

- (void)saveContext {
    NSManagedObjectContext *context = self.persistentContainer.viewContext;
    NSError *error = nil;
    if ([context hasChanges] && ![context save:&error]) {
        // Replace this implementation with code to handle the error appropriately.
        // abort() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
        NSLog(@"Unresolved error %@, %@", error, error.userInfo);
        abort();
    }
}

@end

