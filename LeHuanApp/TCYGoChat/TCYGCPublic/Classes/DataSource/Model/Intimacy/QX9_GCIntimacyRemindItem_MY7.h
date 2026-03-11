//
//  QX9_GCIntimacyRemindItem_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/12/1.
//

#import <Foundation/Foundation.h>
#import "GCGiftModel.h"


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCIntimacyRemindItem_MY7 : NSObject

@property (nonatomic, assign)int64_t user_id;
@property (nonatomic, strong)NSString* user_avatar;

@property (nonatomic, assign)int64_t target_id;
@property (nonatomic, assign)NSString* target_avatar;

@property (nonatomic, strong)GCGiftModel *gift;

@property (nonatomic, strong)NSString *icon;


@property (nonatomic, assign)int32_t type;

// title
@property (nonatomic, strong)NSString *title;

@property (nonatomic, strong)NSString *content;

@property (nonatomic, strong)NSString *detail;





@end

NS_ASSUME_NONNULL_END
