//
//  GCSearchLoactionModel.m
//  AFBrowser
//
//  Created by Apple on 2023/4/26.
//

#import "QX9_GCSearchLoactionModel_MY7.h"
#import <AMapSearchKit/AMapSearchKit.h>
#import <MAMapKit/MAMapKit.h>

@implementation QX9_GCSearchLoactionModel_MY7

- (instancetype)initWithAMapPOI:(AMapPOI *)poi andCurrentLocation:(CLLocation *)currentLocation {
    if (self = [super init]) {
        _name = poi.name;
        _address = poi.address;
        _province = poi.province;
        _city = poi.city;
        _district = poi.district;
        _pcode = poi.pcode;
        _citycode = poi.citycode;
        _adcode = poi.adcode;
        _gridcode = poi.gridcode;
        _latitude = poi.location.latitude;
        _longitude = poi.location.longitude;
        
        CLLocationCoordinate2D loc1 = currentLocation.coordinate;
        CLLocationCoordinate2D loc2 = CLLocationCoordinate2DMake(poi.location.latitude, poi.location.longitude);
        MAMapPoint p1 = MAMapPointForCoordinate(loc1);
        MAMapPoint p2 = MAMapPointForCoordinate(loc2);
        CLLocationDistance distance =  MAMetersBetweenMapPoints(p1, p2);
        _distance = distance;
        
        NSString *detailAddress = @"";
        if (_address.length && ![detailAddress containsString:_address]) {
            detailAddress = [_address stringByAppendingString:detailAddress];
        }
        
        if (_district.length && ![detailAddress containsString:_district]) {
            detailAddress = [_district stringByAppendingString:detailAddress];
        }
        
        if (detailAddress.length) {
            if (_distance > 1000) {
                _locationInfo = [NSString stringWithFormat:@"%.1fkm | %@", (double)(_distance / 1000), detailAddress];
            } else {
                _locationInfo = [NSString stringWithFormat:@"%lldm | %@", _distance, detailAddress];
            }
        } else {
            if (_distance > 1000) {
                _locationInfo = [NSString stringWithFormat:@"%.1fkm", (double)_distance / 1000];
            } else {
                _locationInfo = [NSString stringWithFormat:@"%lldm", _distance];
            }
        }
        
        if (_city.length && ![detailAddress containsString:_city]) {
            detailAddress = [_city stringByAppendingString:detailAddress];
        }
        
        if (_province.length && ![detailAddress containsString:_province]) {
            detailAddress = [_province stringByAppendingString:detailAddress];
        }
        
        _detailAddress = detailAddress;
        
    }
    return self;
}

@end
