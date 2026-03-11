//
//  QX9_GCVideoTitleHeaderView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/5/29.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCVideoTitleHeaderView_MY7 : UITableViewHeaderFooterView

- (void)reloadSection:(NSString *)title;

@property (nonatomic, copy) void(^checkExmpleHandler)(void);

@end

NS_ASSUME_NONNULL_END
