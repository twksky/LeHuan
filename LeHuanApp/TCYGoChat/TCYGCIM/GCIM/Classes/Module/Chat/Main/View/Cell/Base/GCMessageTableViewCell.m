//
//  GCMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/1/12.
//

#import "GCMessageTableViewCell.h"

@implementation GCMessageTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.backgroundColor = UIColor.clearColor;
        self.separatorInset = UIEdgeInsetsMake(0, 0, 0, UIScreen.mainScreen.bounds.size.width);
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        
        // 时间
        _timeBtn = [UIButton new];
        [_timeBtn setTitleColor:[[UIColor whiteColor] colorWithAlphaComponent:0.7] forState:UIControlStateNormal];
        _timeBtn.titleLabel.font = GCFont_Regular(12);
        _timeBtn.contentEdgeInsets = UIEdgeInsetsMake(4, 6, 4, 6);
        _timeBtn.userInteractionEnabled = NO;
        _timeBtn.backgroundColor = [GCColor_Text1 colorWithAlphaComponent:.3];
        [_timeBtn roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [self.contentView addSubview:_timeBtn];
        [_timeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.centerX.offset(0);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachData:(id)data atIndexPath:(NSIndexPath *)indexPath {
    self.data = data;
    self.indexPath = indexPath;
    
    [_timeBtn setTitle:(self.data.showCellTime ? [NSDate stringFromTimeInterval:self.data.timestamp dateFormat:(GCDateFormatChat)] : nil) forState:UIControlStateNormal];
    _timeBtn.hidden = !self.data.showCellTime;

}

/// 添加观察者，子类需要去重载
- (void)addObserves {
    [self.KVOController unobserveAll];
}


@end
