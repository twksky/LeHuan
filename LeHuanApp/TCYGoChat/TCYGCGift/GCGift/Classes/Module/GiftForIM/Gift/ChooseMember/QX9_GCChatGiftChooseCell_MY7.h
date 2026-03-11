//
//  GCChatGiftChooseCell.h
//  GCGift
//
//  Created by xqh on 2022/3/1.
//

#import <UIKit/UIKit.h>
#import "QX9_GCChatGiftChooseModel_MY7.h"
#import <GCPublic/QX9_GCSignView_MY7.h>


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatGiftChooseCell_MY7 : UITableViewCell
///选中/未选中 圈
@property (nonatomic, strong) UIButton *checkBtn;

@property (nonatomic, strong) UIImageView *avatarImgV;

@property (nonatomic, strong) UILabel *nicknameLab;

///爵位
@property (nonatomic, strong) UIImageView *nobleSign;

//性别+年龄
@property (nonatomic, strong) QX9_GCSignView_MY7 *sexAgeView;
//魅力等级
@property (nonatomic, strong) QX9_GCSignView_MY7 *charmLevelView;

@property (nonatomic, strong) QX9_GCChatGiftChooseModel_MY7 *model;


- (void)attachData:(QX9_GCChatGiftChooseModel_MY7 *)model;



@end

NS_ASSUME_NONNULL_END
