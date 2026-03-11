//
//  GCChatSearchMoreMsgCell.h
//  GCIM
//
//  Created by xqh on 2022/2/16.
//

#import <UIKit/UIKit.h>
#import <GCPublic/GCDataSource.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatSearchMoreMsgCell_MY7 : UITableViewCell


@property (nonatomic, copy) NSString *keyword;

@property (nonatomic, strong) GCUserModel *user;


- (void)updateWithMessageModel:(GCMessage *)msg;

@end

NS_ASSUME_NONNULL_END
