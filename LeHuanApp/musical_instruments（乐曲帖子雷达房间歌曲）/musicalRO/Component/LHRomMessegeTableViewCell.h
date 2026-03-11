//
//  LHRomMessegeTableViewCell.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import "LHMSGAllCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface LHRomMessegeTableViewCell : MiBaseNoneCell

//bieren
@property (weak, nonatomic) IBOutlet UIView *taView;

@property (weak, nonatomic) IBOutlet UIImageView *thead;
@property (weak, nonatomic) IBOutlet UILabel *tname;
@property (weak, nonatomic) IBOutlet UILabel *tcontent;

//me
@property (weak, nonatomic) IBOutlet UIView *meView;

@property (weak, nonatomic) IBOutlet UIImageView *head;
@property (weak, nonatomic) IBOutlet UILabel *name;
@property (weak, nonatomic) IBOutlet UILabel *content;

@property (nonatomic, strong) LHRoomMModel *model;

@property (weak, nonatomic) IBOutlet UIButton *repbtn;
@end

NS_ASSUME_NONNULL_END
