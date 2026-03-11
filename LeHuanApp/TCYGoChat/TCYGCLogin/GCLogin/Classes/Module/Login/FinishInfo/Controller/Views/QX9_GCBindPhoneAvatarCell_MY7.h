//
//  QX9_GCBindPhoneAvatarCell_MY7.h
//  GCLogin
//
//  Created by Apple on 2023/10/26.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCLoginFinishInfoModel_MY7;
@class GCUserModel;

@interface QX9_GCBindPhoneAvatarCell_MY7 : UITableViewCell
@property (nonatomic, copy) void(^tapImageHandler)(void);
- (void)updateItems:(QX9_GCLoginFinishInfoModel_MY7 *)model
          userModel:(GCUserModel*)userModel;
@end

NS_ASSUME_NONNULL_END
