/*
This file is part of Darling.

Copyright (C) 2026 Jose Alberto de la Cruz Malena

Darling is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Darling is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

// Los literales de colección que clang emite con mínimo macOS 11, que dyld
// busca en CoreFoundation:
// - @[] y @{}: la dirección de __NSArray0__struct y __NSDictionary0__struct,
//   un objeto fijo (solo el isa) de una clase sin elementos;
// - @[…] con elementos constantes: un NSConstantArray en __DATA (isa, cuenta
//   y puntero a los objetos; el layout lo pone el compilador).
// NSConstantDictionary (@{…}) queda pendiente: no lo pide ninguna app
// probada y su layout no está verificado.
// Ninguno está en el heap: retain y release no hacen nada.

#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSEnumerator.h>
#import <Foundation/NSException.h>
#include <limits.h>
#include <string.h>

@interface __NSArray0 : NSArray
@end

@interface __NSDictionary0 : NSDictionary
@end

@interface NSConstantArray : NSArray
{
    NSUInteger _count;
    const id *_objects;
}
@end

extern char __NSArray0_clase __asm__("_OBJC_CLASS_$___NSArray0");
extern char __NSDictionary0_clase __asm__("_OBJC_CLASS_$___NSDictionary0");

struct { void *isa; } __NSArray0__struct = { &__NSArray0_clase };
struct { void *isa; } __NSDictionary0__struct = { &__NSDictionary0_clase };

#define NS_VACIO_SIN_CONTEO \
    - (id)retain { return self; } \
    - (oneway void)release { } \
    - (id)autorelease { return self; } \
    - (NSUInteger)retainCount { return UINT_MAX; } \
    - (void)dealloc { if (0) [super dealloc]; } \
    - (id)copyWithZone:(NSZone *)zone { return self; }

@implementation __NSArray0

NS_VACIO_SIN_CONTEO

- (NSUInteger)count
{
    return 0;
}

- (id)objectAtIndex:(NSUInteger)index
{
    [NSException raise:NSRangeException format:@"*** -[__NSArray0 objectAtIndex:]: index %lu beyond bounds for empty NSArray",
        (unsigned long)index];
    return nil;
}

@end

@implementation __NSDictionary0

NS_VACIO_SIN_CONTEO

- (NSUInteger)count
{
    return 0;
}

- (id)objectForKey:(id)key
{
    return nil;
}

- (NSEnumerator *)keyEnumerator
{
    return [(NSArray *)&__NSArray0__struct objectEnumerator];
}

@end

@implementation NSConstantArray

NS_VACIO_SIN_CONTEO

- (NSUInteger)count
{
    return _count;
}

- (id)objectAtIndex:(NSUInteger)index
{
    if (index >= _count)
        [NSException raise:NSRangeException format:@"*** -[NSConstantArray objectAtIndex:]: index %lu beyond bounds [0 .. %lu]",
            (unsigned long)index, (unsigned long)_count - 1];
    return _objects[index];
}

- (void)getObjects:(id *)objects range:(NSRange)range
{
    if (NSMaxRange(range) > _count)
        [NSException raise:NSRangeException format:@"*** -[NSConstantArray getObjects:range:]: range beyond bounds"];
    memcpy(objects, _objects + range.location, range.length * sizeof(id));
}

@end
