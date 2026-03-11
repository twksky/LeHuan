//
//  GCChatSettingFamilyApplyCell.h
//  GCIM
//
//  Created by xqh on 2022/2/23.
//
// 家族加入申请、退出申请cell

#import <UIKit/UIKit.h>
#import "QX9_GCChatSettingFamilyApplyModel_MY7.h"


@interface QX9_GCChatSettingFamilyApplyCell_MY7 : UITableViewCell

///选中/未选中 圈
@property (nonatomic, strong) UIButton *checkBtn;

@property (nonatomic, strong) UIImageView *avatarImgV;

@property (nonatomic, strong) UILabel *nicknameLab;
///加入奖励金币
@property (nonatomic, strong) UIButton *rewordBtn;

///原因
@property (nonatomic, strong) UILabel *reasonLab;
///状态按钮 接受、已忽略、已接受
@property (nonatomic, strong) UIButton *applyStatusBtn;

@property (nonatomic, strong) QX9_GCChatSettingFamilyApplyModel_MY7 *model;

@property (nonatomic, copy) void (^statusBtnClickAction)(QX9_GCChatSettingFamilyApplyModel_MY7 *model);
@property (nonatomic, copy) void (^goToUserDetail)(QX9_GCChatSettingFamilyApplyModel_MY7 *model);


- (void)updateCellWithModel:(QX9_GCChatSettingFamilyApplyModel_MY7 *)model;

@end

