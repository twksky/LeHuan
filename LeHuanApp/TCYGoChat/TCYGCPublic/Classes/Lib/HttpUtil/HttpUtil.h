//
//  HttpUtil.h
//  AFBrowser
//
//  Created by Apple on 2023/6/3.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface HttpUtil : NSObject

+ (instancetype)sharedHttp;

- (void)appReportRequest:(NSDictionary*)parames;


// convdata 买点
- (void)appReportConvdata:(NSDictionary*)parames;


///
- (void)getAppBaseConfigWith:(void(^)(BOOL isS))block;
@end

NS_ASSUME_NONNULL_END
