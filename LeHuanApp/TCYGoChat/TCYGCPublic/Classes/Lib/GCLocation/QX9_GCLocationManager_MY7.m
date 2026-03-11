//
//  GCLocationManager.m
//  AFBrowser
//
//  Created by pst on 2022/2/18.
//

#import "QX9_GCLocationManager_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <GCPublic/QX9_GCPermissionLocation_MY7.h>
@interface QX9_GCLocationManager_MY7 ()<AMapLocationManagerDelegate>
/** 定位类 */
@property (nonatomic, strong) AMapLocationManager *locationManager;
@end

@implementation QX9_GCLocationManager_MY7

+ (instancetype)shareInstance {
    static QX9_GCLocationManager_MY7 * instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[QX9_GCLocationManager_MY7 alloc] initUniqueInstance];
    });
    return instance;
}

-(instancetype)initUniqueInstance {
    return [super init];
}

#pragma mark -- lazy
// 定位类
- (AMapLocationManager *)locationManager {
   if (!_locationManager) {
       _locationManager = [[AMapLocationManager alloc] init];
       [_locationManager setDelegate:self];
       //设置期望定位精度
       [_locationManager setDesiredAccuracy:kCLLocationAccuracyBest];
       //设置不允许系统暂停定位
//       [self.locationManager setPausesLocationUpdatesAutomatically:NO];
       //设置允许在后台定位
//       [self.locationManager setAllowsBackgroundLocationUpdates:YES];
       //设置定位超时时间
       [self.locationManager setLocationTimeout:10];
       //设置逆地理超时时间
       [self.locationManager setReGeocodeTimeout:5];
   }
   return _locationManager;
}

#pragma mark -- action
// 停止定位
- (void)stopLocation
{
    //停止定位
    [self.locationManager stopUpdatingLocation];
    [self.locationManager setDelegate:nil];
}

/**
 *  开始单次定位
 *  isUpdate: 是否需要更新定位信息到服务器（目前需要更新的点：1、首次获取权限时；2、启动app时；3、个人中心点击资料预览时）
 */
-(void)startSingleLocationWithIsUpdateServer:(BOOL)isUpdate completionBlock:(AMapLocatingCompletionBlock)completionBlock{
    //进行单次定位请求
    [self.locationManager requestLocationWithReGeocode:YES completionBlock:^(CLLocation *location, AMapLocationReGeocode *regeocode, NSError *error) {
        GCLog(@"经度:%lf 纬度:%lf",location.coordinate.longitude,location.coordinate.latitude);
        GCLog(@"%@%@",regeocode.province,regeocode.city);
        MWCache.province = NoneNullString(regeocode.province);
        MWCache.city = NoneNullString(regeocode.city);
        MWCache.longitude = @(location.coordinate.longitude);
        MWCache.latitude = @(location.coordinate.latitude);
        !completionBlock ?: completionBlock(location,regeocode,error);
        // 更新定位
        if (isUpdate) {
            [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    GCLog(@"更新定位成功");
                }
            }]setUpdateLocationWithLongitude:location.coordinate.longitude latitude:location.coordinate.latitude province:regeocode.province city:regeocode.city];
        }
    }];
}

#pragma mark - AMapLocationManager Delegate
- (void)amapLocationManager:(AMapLocationManager *)manager doRequireLocationAuth:(CLLocationManager *)locationManager
{
    [locationManager requestAlwaysAuthorization];
}

- (void)dealloc
{
    [self stopLocation];
}
@end
