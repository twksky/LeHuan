//
//  GCWriteOffListTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/3/2.
//

#import "QX9_GCWriteOffListTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCPlistInfo_MY7.h"
@interface QX9_GCWriteOffListTableViewCell_MY7()
/* 背景 */
@property(nonatomic,strong)UIView *bgView;
/* 主标题 */
@property(nonatomic,strong)UILabel *titLab;
/* 副标题 */
@property(nonatomic,strong)UILabel *descLab;
@end

@implementation QX9_GCWriteOffListTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}

#pragma mark - UI

-(void)configSubview{
    // 背景
    [self.contentView addSubview:self.bgView];
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.bottom.mas_equalTo(-16);
        make.top.offset(0);
    }];
    // 主标题
    [self.bgView addSubview:self.titLab];
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.mas_equalTo(12);
//        make.height.mas_equalTo(44);
    }];
    // 副标题
    [self.bgView addSubview:self.descLab];
    [self.descLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.equalTo(self.titLab.mas_bottom).mas_offset(10);
        make.bottom.mas_equalTo(-12);
    }];
}

-(UIView *)bgView{
    if (!_bgView) {
        _bgView = [UIView new];
        _bgView.backgroundColor = [UIColor whiteColor];
        GCViewRadius(_bgView, 10);
    }
    return _bgView;
}
-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = GCColor_Text1;
        _titLab.font = GCFont_Regular(14);
        _titLab.numberOfLines = 0;
        NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:@"注销账号前请仔细阅读《注销提醒》，点击确认则代表您已阅读并同意以下内容："];
        NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
        style.lineHeightMultiple = 1.12;
        attr.yy_paragraphStyle = style;
        _titLab.attributedText = attr;
    }
    return _titLab;
}
-(UILabel *)descLab{
    if (!_descLab) {
        _descLab = [UILabel new];
        _descLab.textColor = GCColor_Text3;
        _descLab.font = GCFont_Regular(12);
        _descLab.numberOfLines = 0;
        
        NSString *tips = [NSString stringWithFormat:@"1、注销72小时冷静期说明：您的账号自申请注销之时起的72小时内为账号注销冷静期，若您在此期间撤回注销申请，则账号可恢复使用；若您未撤回注销申请，则72小时后账号注销成功。\n2、%@账号一旦注销成功是不可恢复的操作，您的好友无法再与您取得联系（包括好友，关注，粉丝，家族等）\n3、在您确认并成功注销您的%@账号后，您将无法再使用本账号。账户剩余金币、积分、魅力值、土豪值、贵族等收益相关数据在注销成功后将清空，如产生利益损失，由账号注销发起者承担。\n4、注销后，您绑定的手机/微信/QQ/苹果将会解绑，解绑后可再次注册%@。\n5、如您的%@账号被他人投诉、被国家机关调查或正处于诉讼、仲裁程序中，%@有权自行终止您的%@账号的注销而无需得到您的同意。",kAppName,kAppName,kAppName,kAppName,kAppName,kAppName];
        
       
        
        NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:tips];
        NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
        style.lineHeightMultiple = 1.31;
        attr.yy_paragraphStyle = style;
        _descLab.attributedText = attr;
    }
    return _descLab;
}
@end
