//
//  LHRomMessegeTableViewCell.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import "LHRomMessegeTableViewCell.h"


@implementation LHRomMessegeTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    self.backgroundColor = [UIColor clearColor];
//    self.head.onClick(^(){
//        [[MiPushFuncObject shared] pushOther:self.model.userId];
//    });
    self.thead.onClick(^(){
        
    });
}

-(void)setModel:(LHRoomMModel *)model{
    _model = model;
    self.content.str(model.text);
    self.tcontent.str(model.text);
    self.name.str(model.name);
    self.tname.str(model.name);

    self.head.img(@"#lh_logo_sys");
    self.thead.img(@"#lh_logo_sys");
    
    if (NO) {
        //自己
        self.meView.hidden = NO;
        self.taView.hidden = YES;
    }else{
        self.meView.hidden = YES;
        self.taView.hidden = NO;
    }
}
- (IBAction)repAct:(id)sender {
//    LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "report reAct") { code, msg in
//        Global_lh_Current_VC.view.showmsg("report success. Please wait for manual verification")
//    } failure: { code, msg in
//        Global_lh_Current_VC.view.showmsg("report success. Please wait for manual verification")
//    }
    [Global_lh_Current_VC.view showmsg:@"We have received your report"];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}


@end
