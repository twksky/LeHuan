//
//  UIViewController+MWAlerter.m
//  MWAlerter
//
//  Created by apple on 2022/1/21.
//

#import "UIViewController+MWAlerter.h"
#import "MWAlerter.h"

@implementation UIViewController (MWAlerter)

/// 构造方法：自定义弹窗
- (MWAlerter *)alertCustomView:(UIView *)view alertOption:(MWAlerterOption)option hideWhenTouchOutside:(BOOL)hideWhenTouchOutside  {
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:view alertOption:option hideWhenTouchOutside:hideWhenTouchOutside];
    maker.superView = self.view;
    return [MWAlerter alertMaker:maker];
}

/// 构造方法：通用按钮弹窗
- (MWAlerter *)alertTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:title msg:msg leftTitle:leftTitle leftAction:leftAction rightTitle:rightTitle rightAction:rightAction hideWhenTouchOutside:hideWhenTouchOutside];
    maker.superView = self.view;
    return [MWAlerter alertMaker:maker];
}

/// 构造方法：通用按钮底部弹窗
- (MWAlerter *)alertSheetTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
    MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:title msg:msg leftTitle:leftTitle leftAction:leftAction rightTitle:rightTitle rightAction:rightAction hideWhenTouchOutside:hideWhenTouchOutside];
    maker.superView = self.view;
    return [MWAlerter alertMaker:maker];
}

/// 构造方法：底部带取消样式的列表选项弹窗
- (MWAlerter *)alertSheetTitle:(id)title items:(NSArray *)items itemAction:(MWAlerterSelectedItemHandler)itemAction {
    MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:title items:items itemAction:itemAction];
    maker.superView = self.view;
    return [MWAlerter alertMaker:maker];
}

/// 构造方法：自定义底部弹窗
- (MWAlerter *)alertCustomSheetTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterHandler)rightAction items:(id)items itemAction:(MWAlerterSelectedItemHandler)itemAction bottomTitle:(NSString *)bottomTitle bottomAction:(MWAlerterHandler)bottomAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomSheetTitle:title msg:msg leftTitle:leftTitle leftAction:leftAction rightTitle:rightTitle rightAction:rightAction items:items itemAction:itemAction bottomTitle:bottomTitle bottomAction:bottomAction hideWhenTouchOutside:hideWhenTouchOutside];
    maker.superView = self.view;
    return [MWAlerter alertMaker:maker];
}


@end
