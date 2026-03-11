//
//  QX9_EditWeiChatAlertView_MY7.h
//  GCMine
//
//  Created by Apple on 2023/5/9.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCEditWeiChatAlertView_MY7 : UIView
/// 取消回调
@property (nonatomic, copy) void(^cancelHandler)(void);

@property (nonatomic, copy) void(^successHandler)(void);


- (void)updateView:(NSString *)account;





@end

NS_ASSUME_NONNULL_END
