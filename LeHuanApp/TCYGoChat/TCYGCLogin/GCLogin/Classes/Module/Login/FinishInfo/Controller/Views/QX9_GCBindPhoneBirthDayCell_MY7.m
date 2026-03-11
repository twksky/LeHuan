//
//  QX9_GCBindPhoneBirthDayCell_MY7.m
//  GCLogin
//
//  Created by Apple on 2023/10/26.
//

#import "QX9_GCBindPhoneBirthDayCell_MY7.h"
#import "QX9_GCLoginFinishInfoModel_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCImproveInfoBaseView_MY7.h"



@interface QX9_GCBindPhoneBirthDayCell_MY7 ()
@property (nonatomic, strong)UIButton *arrowBtn;
@property (nonatomic ,strong)QX9_GCImproveInfoBaseView_MY7 *bgView;
@property (nonatomic, strong)QX9_GCLoginFinishInfoModel_MY7 *infoModel;
@property (nonatomic, strong)UILabel *birthLabel;

@property (nonatomic, strong)UILabel *tipsLabel;

@end

@implementation QX9_GCBindPhoneBirthDayCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self configSubViews];
    }
    return self;
}


- (void)configSubViews
{
    CGFloat topOffsetY = 15;
    CGFloat infoH = 50;
    CGFloat offsetX = 32;
    [self.contentView addSubview:self.bgView];
   // [self.bgView addSubview:self.arrowBtn];
    [self.contentView addSubview:self.tipsLabel];
    [self.bgView addSubview:self.birthLabel];
   
   
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topOffsetY);
        make.left.right.equalTo(self.contentView);
        make.height.equalTo(@(infoH));
    }];
    
    /*
    [self.arrowBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.bgView.mas_centerY);
        make.right.equalTo(self.contentView).offset(-32-offsetX);
        make.width.height.equalTo(@(22));
    }];*/
    
    [self.tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(65);
        make.centerX.equalTo(self.contentView);
        make.height.equalTo(@(30));
    }];
    
    [self.birthLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.bgView.mas_centerY);
        make.left.equalTo(self.bgView.mas_left).offset(offsetX + 24);
        make.right.equalTo(self.bgView.mas_right).offset(-16);
        make.height.equalTo(@(infoH));
    }];
   
}

- (void)updateItems:(QX9_GCLoginFinishInfoModel_MY7 *)model
{
    _infoModel = model;
    
    /*
    self.infoModel.birthDay = [date timeIntervalSince1970] * 1000;
    NSDateFormatter *birthdayDateFormatter = [[NSDateFormatter alloc] init];
    birthdayDateFormatter.dateFormat = @"yyyy年MM月dd日";
    NSString *selDateString = [birthdayDateFormatter stringFromDate:date];*/
    
    if(model.birthDay >0 ){
        NSString *time =  [NSDate stringFromTimeInterval:model.birthDay formatString:@"yyyy年MM月dd日"];
        self.birthLabel.text = time;
        self.birthLabel.textColor = GCColor_Text1;
        
    }else{
       // self.birthLabel.text = @"";
        self.birthLabel.text = @"出生日期";
        self.birthLabel.textColor = [UIColor colorWithHexString:@"#AEADB2"];
       
    }
    
}

#pragma mark - getter
- (QX9_GCImproveInfoBaseView_MY7 *)bgView
{
    if(!_bgView){
        _bgView = QX9_GCImproveInfoBaseView_MY7.new;
        [_bgView setTitleText:@"生日"];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(chooseBirthDay)];
        [_bgView addGestureRecognizer:tap];
    }
    return _bgView;
}

- (UIButton *)arrowBtn
{
    if(!_arrowBtn){
        _arrowBtn = UIButton.new;
        [_arrowBtn setImage:[GCLoginModuleService imageNamed:@"improve_gray_back"] forState:UIControlStateNormal];
       // [_arrowBtn addTarget:self action:@selector(refreshActions) forControlEvents:UIControlEventTouchUpInside];
        //[_arrowBtn setEnlargeEdge:10];
    }
    return _arrowBtn;
}

- (UILabel *)tipsLabel
{
    if(!_tipsLabel){
        _tipsLabel = UILabel.new;
        _tipsLabel.text = @"本平台目前只对18岁以上用户开放注册";
        _tipsLabel.textAlignment = NSTextAlignmentCenter;
        _tipsLabel.font = GCFont(10);
        _tipsLabel.textColor = GCColor_Text4;
    }
    return _tipsLabel;
}

-(UILabel *)birthLabel{
    if (!_birthLabel) {
        _birthLabel = [UILabel new];
        _birthLabel.textColor = GCColor_Text1;
        _birthLabel.font = GCFont(16);
    }
    return _birthLabel;
}



#pragma mark -actions
- (void)chooseBirthDay
{
    if(self.pickBirthDayHandler){
        self.pickBirthDayHandler();
    }
}

@end
