//
//  GCCreateAudioPlayRoomNameView.m
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/6/21.
//

#import "QX9_GCCreateAudioPlayRoomNameView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <AFModule/AFTextModule.h>

@interface QX9_GCCreateAudioPlayRoomNameView_MY7()<UITextFieldDelegate>
/* 标题 */
@property(nonatomic,strong)UILabel *titLab;
/* 文本背景 */
@property(nonatomic,strong)UIView *textBgView;
/* 随机房间名 */
@property(nonatomic,strong)UIButton *changeBtn;
/* 房间名 */
@property(nonatomic,strong)UITextField *roomNameTF;

@end

@implementation QX9_GCCreateAudioPlayRoomNameView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data
- (void)setModel:(QX9_GCCreateAudioPlayRoomCustomModel_MY7 *)model{
    _model = model;
    self.roomNameTF.text = [self getRandomName];
}
#pragma mark - UI

-(void)configSubview{
    // 标题
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.top.offset(0);
        make.height.mas_equalTo(22);
    }];
    // 背景
    [self addSubview:self.textBgView];
    [self.textBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.height.mas_equalTo(40);
        make.top.equalTo(self.titLab.mas_bottom).mas_offset(4);
    }];
    // 随机按钮
    [self.textBgView addSubview:self.changeBtn];
    [self.changeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(22, 22));
        make.right.mas_equalTo(-10);
        make.centerY.offset(0);
    }];
    // 房间名
    [self.textBgView addSubview:self.roomNameTF];
    [self.roomNameTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(10);
        make.height.mas_equalTo(22);
        make.centerY.offset(0);
        make.right.mas_equalTo(-(20 + 22));
    }];
}
-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = GCColorFromStringA(@"FFFFFF", 0.4);
        _titLab.font = GCFont_Regular(11);
        _titLab.text = @"房间名称";
        [self addSubview:_titLab];
    }
    return _titLab;
}
-(UIView *)textBgView{
    if (!_textBgView) {
        _textBgView = [UIView new];
        _textBgView.backgroundColor = GCColorFromStringA(@"FFFFFF", 0.2);
        GCViewRadius(_textBgView, 10);
    }
    return _textBgView;
}
-(UIButton *)changeBtn{
    if (!_changeBtn) {
        _changeBtn = [UIButton new];
        [_changeBtn addTarget:self action:@selector(changeClicked:) forControlEvents:UIControlEventTouchUpInside];
        [_changeBtn mwui_setEnlargeEdgeWithLen:10];
        [_changeBtn setImage:[GCRoomModuleService imageNamed:@"room_name_chage_icon"] forState:0];
    }
    return _changeBtn;
}
/** roomNameTF */
-(UITextField *)roomNameTF{
    if (!_roomNameTF) {
        _roomNameTF = [UITextField new];
        _roomNameTF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"请输入房间名" attributes:@{NSFontAttributeName: GCFont_Regular(14), NSForegroundColorAttributeName: GCColor_Text4}];
        _roomNameTF.textColor = UIColor.whiteColor;
        _roomNameTF.font = GCFont_Regular(14);
        _roomNameTF.delegate = self;
        _roomNameTF.tintColor = GCColor_Text1;
        _roomNameTF.module.maxLenght = 13;
        _roomNameTF.tintColor = UIColor.whiteColor;
        [_roomNameTF addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    }
    return _roomNameTF;
}

#pragma mark -- 代理UITextFieldDelegate

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if ([string isEqualToString:@" "]) {
        return NO;
    }
    // 过滤空格
    NSString *newText = [[string componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] componentsJoinedByString:@""];
    string = newText;
    
    return YES;
}

- (void)textFieldDidChange:(UITextField *)textField {
    
    self.model.name = textField.text;
}
#pragma mark - event
// 随机房间名
-(void)changeClicked:(UIButton *)button{
    self.roomNameTF.text = [self getRandomName];
}
// 获取随机昵称
-(NSString *)getRandomName{
    NSString *resultString  = @"";
    NSBundle *bundle = [GCRoomModuleService assetsBundle];
    NSString *url;
    // 拍拍
    if (self.model.roomType == GCRoomModeAuction) {
        url = [bundle pathForResource:@"auction_name" ofType:@"json"];
    }
    else if (self.model.roomType == GCRoomModeMatchMaking){
        url = [bundle pathForResource:@"matchMaking_name" ofType:@"json"];
    }
    //加载JSON文件
    NSData *data = [NSData dataWithContentsOfFile:url.length ? url : @""];
    if (data) {
        // A:形容词
        NSArray *arr = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        int index = [NSString gc_getRandomNumber:0 to:(int)arr.count - 1];
        resultString = arr[index];
    }
    self.model.name = resultString;
    return resultString;
}
@end
