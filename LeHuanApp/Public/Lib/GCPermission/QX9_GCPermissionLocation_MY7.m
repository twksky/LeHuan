//
//  QX9_GCPermissionLocation_MY7.m
//  GCPublic
//
//  Created by xqh on 2022/1/21.
//

#import "QX9_GCPermissionLocation_MY7.h"


@interface QX9_GCPermissionLocation_MY7()<CLLocationManagerDelegate>

@property(nonatomic,strong) CLLocationManager *locationManager;
@property (nonatomic, copy) void (^permissionCompletion)(BOOL granted,BOOL firstTime);
@property (nonatomic, assign) BOOL firstTime;

@end

@implementation QX9_GCPermissionLocation_MY7


+ (instancetype)sharedManager
{
    static QX9_GCPermissionLocation_MY7* _sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _sharedInstance = [[QX9_GCPermissionLocation_MY7 alloc] init];
    });
    
    return _sharedInstance;
}


+ (BOOL)isServicesEnabled
{
    return [CLLocationManager locationServicesEnabled];
}

+ (BOOL)authorized
{
    if (@available(iOS 14,*))
    {
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_14_0
        NSLog(@"222");
        [[QX9_GCPermissionLocation_MY7 sharedManager].locationManager requestWhenInUseAuthorization];
        CLAuthorizationStatus authorizationStatus = [[QX9_GCPermissionLocation_MY7 sharedManager].locationManager authorizationStatus];
        return (authorizationStatus == kCLAuthorizationStatusAuthorizedAlways || authorizationStatus == kCLAuthorizationStatusAuthorizedWhenInUse);
#endif
    }
    
    if (@available(iOS 8,*)) {
        NSLog(@"333");
        CLAuthorizationStatus authorizationStatus = [CLLocationManager authorizationStatus];
        
        return (authorizationStatus == kCLAuthorizationStatusAuthorizedAlways || authorizationStatus == kCLAuthorizationStatusAuthorizedWhenInUse);
    }

   
    return YES;
}

+ (CLAuthorizationStatus)authorizationStatus;
{
    if (@available(iOS 14,*))
    {
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_14_0

        CLAuthorizationStatus authorizationStatus = [[QX9_GCPermissionLocation_MY7 sharedManager].locationManager authorizationStatus];
        return authorizationStatus;
#endif
    }
    
    return  [CLLocationManager authorizationStatus];
}

+ (void)authorizeWithCompletion:(void(^)(BOOL granted,BOOL firstTime))completion;
{
    CLAuthorizationStatus authorizationStatus = [CLLocationManager authorizationStatus];
    [QX9_GCPermissionLocation_MY7 sharedManager].firstTime = NO;
    switch (authorizationStatus) {
        case kCLAuthorizationStatusAuthorizedAlways://kCLAuthorizationStatusAuthorized both equal 3
        case kCLAuthorizationStatusAuthorizedWhenInUse:
        {
            if (completion) {
                completion(YES,NO);
            }
        } break;
        case kCLAuthorizationStatusNotDetermined:
        {
            if (![self isServicesEnabled]) {
                if (completion) {
                    completion(NO,NO);
                }
                return;
            }
            [QX9_GCPermissionLocation_MY7 sharedManager].firstTime = YES;

            [[QX9_GCPermissionLocation_MY7 sharedManager] startGPS:completion];
        }
            break;
        case kCLAuthorizationStatusDenied:
        case kCLAuthorizationStatusRestricted: {
            if (completion) {
                completion(NO,NO);
            }
        } break;
    }
}

- (CLLocationManager*)locationManager
{
    if (!_locationManager) {
        
        _locationManager = [[CLLocationManager alloc] init];
        [_locationManager requestWhenInUseAuthorization];
    }
    return _locationManager;
}

- (void)startGPS:(void(^)(BOOL granted,BOOL firstTime))completion
{
    if (_locationManager) {
        [self stopGPS];
    }
    
    self.permissionCompletion = completion;
    
    self.locationManager.delegate = self;
    self.locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation;
    
    if (@available(iOS 8,*)) {
        
        if ([CLLocationManager authorizationStatus] == kCLAuthorizationStatusNotDetermined) {
            BOOL hasAlwaysKey = [[NSBundle mainBundle]
                                 objectForInfoDictionaryKey:@"NSLocationAlwaysUsageDescription"] != nil;
            BOOL hasWhenInUseKey =
            [[NSBundle mainBundle] objectForInfoDictionaryKey:@"NSLocationWhenInUseUsageDescription"] !=
            nil;
            if (hasAlwaysKey) {
                [_locationManager requestAlwaysAuthorization];
            } else if (hasWhenInUseKey) {
                [_locationManager requestWhenInUseAuthorization];
            } else {
                // At least one of the keys NSLocationAlwaysUsageDescription or
                // NSLocationWhenInUseUsageDescription MUST be present in the Info.plist
                // file to use location services on iOS 8+.
                NSAssert(hasAlwaysKey || hasWhenInUseKey,
                         @"To use location services in iOS 8+, your Info.plist must "
                         @"provide a value for either "
                         @"NSLocationWhenInUseUsageDescription or "
                         @"NSLocationAlwaysUsageDescription.");
            }
        }
    }
    [self.locationManager startUpdatingLocation];
}

- (void)stopGPS
{
    if (_locationManager)
    {
        [_locationManager stopUpdatingLocation];
        _locationManager = nil;
    }
}

-(void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status
{
    switch (status) {
        case kCLAuthorizationStatusNotDetermined:
        {
            //access permission,first callback this status
            [self stopGPS];
            if (_permissionCompletion) {
                _permissionCompletion(NO,NO);
            }
            self.permissionCompletion = nil;
        }
            break;
        case kCLAuthorizationStatusAuthorizedWhenInUse:
        case kCLAuthorizationStatusAuthorizedAlways: {
            
            [self stopGPS];
            if (_permissionCompletion) {
                _permissionCompletion(YES,self.firstTime);
            }
            self.permissionCompletion = nil;
        }
            break;
        case kCLAuthorizationStatusDenied:
        case kCLAuthorizationStatusRestricted: {
            
            [self stopGPS];
            if (_permissionCompletion) {
                _permissionCompletion(NO,self.firstTime);
            }
            self.permissionCompletion = nil;
            break;
        }
    }
    
}






@end
