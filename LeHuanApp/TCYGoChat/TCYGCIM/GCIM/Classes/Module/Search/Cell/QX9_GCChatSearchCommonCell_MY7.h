//
//  GCChatSearchMessageCell.h
//  GCIM
//
//  Created by xqh on 2022/1/25.
//
// 消息-搜索-消息cell


#import <UIKit/UIKit.h>
#import "QX9_GCChatSearchModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatSearchCommonCell_MY7 : UITableViewCell

@property (nonatomic, copy) NSString *keyword;

- (void)updateWithModel:(QX9_GCChatSearchModel_MY7 *)model;

@end

NS_ASSUME_NONNULL_END
