//
//  GCSearchLoactionModel.h
//  AFBrowser
//
//  Created by Apple on 2023/4/26.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class AMapPOI;
@class CLLocation;

@interface QX9_GCSearchLoactionModel_MY7 : NSObject

@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) NSString *address;
@property (nonatomic, copy) NSString *province;
@property (nonatomic, copy) NSString *city;
@property (nonatomic, copy) NSString *district;
@property (nonatomic, copy) NSString *pcode;
@property (nonatomic, copy) NSString *citycode;
@property (nonatomic, copy) NSString *adcode;
@property (nonatomic, copy) NSString *gridcode;
@property (nonatomic, assign) double latitude;
@property (nonatomic, assign) double longitude;
@property (nonatomic, assign) long long distance;

@property (nonatomic, copy) NSString *detailAddress;
@property (nonatomic, copy) NSString *locationInfo;

@property (nonatomic, assign) BOOL isSelected;

- (instancetype)initWithAMapPOI:(AMapPOI *)poi andCurrentLocation:(CLLocation *)currentLocation ;

@end

NS_ASSUME_NONNULL_END
