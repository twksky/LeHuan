//
//  LHMessageListTableViewCell.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import "LHMSGAllCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface LHMessageListTableViewCell : MiBaseNoneCell
@property (nonatomic,weak) IBOutlet UIImageView *head;
@property (nonatomic,weak) IBOutlet UILabel *name;
@property (nonatomic,weak) IBOutlet UILabel *content;
@property (nonatomic,weak) IBOutlet UILabel *time;
@property (nonatomic,weak) IBOutlet UILabel *unRead;
@property (nonatomic,weak) IBOutlet NSLayoutConstraint *unReadConstraintW;
@property (nonatomic,weak) IBOutlet NSLayoutConstraint *unReadConstraintH;

@property(strong,nonatomic)LHMessageModel *model;//list

@property (nonatomic,weak) IBOutlet NSLayoutConstraint *reSendConstraintW;
@property (nonatomic,weak) IBOutlet UIImageView *reSendBtn;

@property (nonatomic,weak) IBOutlet UILabel *city;

@property (nonatomic,weak) IBOutlet UIView *onlineDot;
@property (nonatomic,weak) IBOutlet UIImageView *guan;

@property (weak, nonatomic) IBOutlet UIImageView *lh_cellbg;

-(void)lh_online_act;
-(void)lh_No_online_act;

@end

NS_ASSUME_NONNULL_END
