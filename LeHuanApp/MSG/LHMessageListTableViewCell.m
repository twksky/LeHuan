//
//  LHMessageListTableViewCell.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import "LHMessageListTableViewCell.h"


@implementation LHMessageListTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    self.backgroundColor = [UIColor clearColor];
}

-(void)setModel:(LHMessageModel *)model{
    _model = model;
    self.guan.hidden = YES;
    if (model.socketEnum == Go_Socket_Type_Notice) {
        //System Message
        self.lh_cellbg.hidden = YES;
        if (model.sendUser.userId == Go_Socket_MSG_UID_Sys) {
            self.name.text = @"System Message";
            self.head.img(@"#lh_logo_sys");
            [self lh_online_act];
        }
        if (model.sendUser.userId == Go_Socket_MSG_UID_Sys_1) {
            self.lh_cellbg.hidden = NO;
            self.lh_cellbg.img(@"msgbg1");
            self.name.text = @"Junior Music Room";
            self.head.img(@"#lh_no_1");
            [self lh_No_online_act];
        }
        if (model.sendUser.userId == Go_Socket_MSG_UID_Sys_2) {
            self.lh_cellbg.hidden = NO;
            self.lh_cellbg.img(@"msgbg2");
            self.name.text = @"Intermediate skill room with more";
            self.head.img(@"#lh_no_2");
            [self lh_No_online_act];
        }
        if (model.sendUser.userId == Go_Socket_MSG_UID_Sys_3) {
            self.lh_cellbg.hidden = NO;
            self.lh_cellbg.img(@"msgbg3");
            self.name.text = @"Advanced music listening space";
            self.head.img(@"#lh_no_3");
            [self lh_No_online_act];
        }
//        if (model.sendUser.userId == Go_Socket_MSG_UID_Sys_4) {
//            self.lh_cellbg.hidden = NO;
//            self.lh_cellbg.img(@"msgbg4");
//            self.name.text = @"唢呐房";
//        }
        self.content.text = [model lh_StringMsgList_Func];
        self.time.text = [LHAppUtiTool miMsgTimeFunc:model.sendTime];
        [self miTextUnReadFunc:model.unRead];
        self.reSendBtn.hidden = YES;
        self.reSendConstraintW.constant = 0;
        self.guan.hidden = NO;
        return;
    }
    BOOL isSder = model.isME;
    self.name.text = isSder?model.toUser.name:model.sendUser.name;
    [self.head sd_setImageWithURL:Url(isSder?model.toUser.head:model.sendUser.head)];
  
    
    self.time.text = [LHAppUtiTool miMsgTimeFunc:model.sendTime];
    [self miTextUnReadFunc:model.unRead];
    if (model.deliveryState == Go_Socket_Send_State_AlreadyDelivered) {
        self.reSendBtn.hidden = YES;
        
        self.reSendConstraintW.constant = 0;
        self.content.text = [model lh_StringMsgList_Func];
        self.content.color(@"#999999");
    }else{
        self.reSendBtn.hidden = NO;
        
        self.reSendConstraintW.constant = 15;
        self.content.text = Str(@" %@",[model lh_StringMsgList_Func]);
        self.content.color(@"#999999");
    }
//    if ([model.online.status isEqual:@"lhOline_On"]) {
//        [self lh_online_act];
//    }else{
//        [self lh_No_online_act];
//    }
}

-(void )miTextUnReadFunc:(int)unRead{
    if (unRead>0) {
        self.unRead.hidden = NO;
        if (unRead<10) {
            self.unRead.text = Str(unRead);
            self.unReadConstraintW.constant = 16;
            self.unReadConstraintH.constant = 16;
            return;
        }
        if (unRead<=99){
            self.unRead.text = Str(unRead);
            self.unReadConstraintW.constant = 20;
            self.unReadConstraintH.constant = 16;
            return;
        }
        if (unRead>99){
            self.unRead.text = Str(@"99+");
            self.unReadConstraintW.constant = 26;
            self.unReadConstraintH.constant = 16;
            return;
        }
    }else{
        self.unRead.hidden = YES;
        self.unRead.text = @"";
        return;
    }
}

- (void)setHighlighted:(BOOL)highlighted animated:(BOOL)animated {
    [super setHighlighted:highlighted animated:animated];
    self.unRead.backgroundColor = Color(@"#F41616");
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

-(void)lh_online_act{
//    self.online.hidden = NO;
    self.onlineDot.hidden = NO;
    self.onlineDot.backgroundColor = [LHAppUtiTool lh_db_onlineMiColor:self.model.online.status];
}

-(void)lh_No_online_act{
//    self.online.hidden = YES;
    self.onlineDot.hidden = YES;
}

@end
