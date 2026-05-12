{$CODEPAGE UTF8}
program project1;

uses
  crt, windows;   // windows для SetConsoleOutputCP

type
  TSection = (secAddFirst, secAddLast, secDelete, secShow, secClear, secExit);
  PNode = ^TNode;
  TNode = record
    data: integer;
    next, prev: PNode;
  end;

var
  MenuPos: TSection;
  head: PNode;
  Done: array[1..6] of boolean;

{================ СПИСОК =================}

procedure InitList;
begin
  head := nil;
end;

procedure AddFirst(x: integer);
var
  newNode, last: PNode;
begin
  New(newNode);
  newNode^.data := x;
  if head = nil then
  begin
    newNode^.next := newNode;
    newNode^.prev := newNode;
    head := newNode;
  end
  else
  begin
    last := head^.prev;
    newNode^.next := head;
    newNode^.prev := last;
    last^.next := newNode;
    head^.prev := newNode;
    head := newNode;
  end;
end;

procedure AddLast(x: integer);
var
  newNode, last: PNode;
begin
  New(newNode);
  newNode^.data := x;
  if head = nil then
  begin
    newNode^.next := newNode;
    newNode^.prev := newNode;
    head := newNode;
  end
  else
  begin
    last := head^.prev;
    newNode^.next := head;
    newNode^.prev := last;
    last^.next := newNode;
    head^.prev := newNode;
  end;
end;

procedure DeleteValue(x: integer);
var
  cur: PNode;
  found: boolean;
begin
  if head = nil then
  begin
    writeln('Список пуст!');
    readkey;
    exit;
  end;
  cur := head;
  found := false;
  repeat
    if cur^.data = x then
    begin
      found := true;
      if cur^.next = cur then
        head := nil
      else
      begin
        cur^.prev^.next := cur^.next;
        cur^.next^.prev := cur^.prev;
        if cur = head then
          head := cur^.next;
      end;
      Dispose(cur);
      break;
    end;
    cur := cur^.next;
  until cur = head;
  if not found then
  begin
    writeln('Элемент не найден!');
    readkey;
  end;
end;

procedure ShowList;
var
  cur: PNode;
begin
  clrscr;
  writeln('Текущий список:');
  writeln;
  if head = nil then
  begin
    writeln('Список пуст.');
    readkey;
    exit;
  end;
  cur := head;
  repeat
    write(cur^.data, ' ');
    cur := cur^.next;
  until cur = head;
  writeln;
  readkey;
end;

procedure ClearList;
begin
  while head <> nil do
    DeleteValue(head^.data);
end;

{================ ОФОРМЛЕНИЕ =================}

procedure Header;
begin
  writeln('========================================');
  writeln(' ЦИКЛИЧЕСКИЙ ДВУХСВЯЗНЫЙ СПИСОК');
  writeln('========================================');
  writeln;
end;

procedure Draw;
const
  Names: array[1..6] of string = (
    'Добавить в начало',
    'Добавить в конец',
    'Удалить элемент',
    'Показать список',
    'Очистить список',
    'Выход'
  );
var
  i: integer;
begin
  clrscr;
  Header;
  for i := 1 to 6 do
  begin
    if MenuPos = TSection(i-1) then
      write(' > ')
    else
      write('   ');
    write(Names[i]);
    if Done[i] then
      write(' [OK]');
    writeln;
  end;
  writeln;
  writeln('Стрелки вверх/вниз - выбор   Enter - выполнить   Esc - выход');
end;

{================ ДЕЙСТВИЯ =================}

procedure DoAddFirst;
var
  x: integer;
begin
  clrscr;
  Header;
  write('Введите значение: ');
  readln(x);
  AddFirst(x);
  Done[1] := true;
  readkey;
end;

procedure DoAddLast;
var
  x: integer;
begin
  clrscr;
  Header;
  write('Введите значение: ');
  readln(x);
  AddLast(x);
  Done[2] := true;
  readkey;
end;

procedure DoDelete;
var
  x: integer;
begin
  clrscr;
  Header;
  write('Введите значение для удаления: ');
  readln(x);
  DeleteValue(x);
  Done[3] := true;
  readkey;
end;

procedure DoShow;
begin
  ShowList;
  Done[4] := true;
end;

procedure DoClear;
begin
  clrscr;
  Header;
  ClearList;
  writeln('Список очищен.');
  Done[5] := true;
  readkey;
end;

{================ УПРАВЛЕНИЕ =================}

procedure Control;
var
  k: char;
begin
  repeat
    Draw;
    k := readkey;
    if k = #0 then
    begin
      k := readkey;
      case k of
        #72: if MenuPos = secAddFirst then
            MenuPos := secExit
          else
            MenuPos := pred(MenuPos);
        #80: if MenuPos = secExit then
            MenuPos := secAddFirst
          else
            MenuPos := succ(MenuPos);
      end;
    end
    else if k = #13 then
      case MenuPos of
        secAddFirst: DoAddFirst;
        secAddLast: DoAddLast;
        secDelete: DoDelete;
        secShow: DoShow;
        secClear: DoClear;
        secExit: exit;
      end;
  until k = #27;
end;

{================ MAIN =================}

var
  i: integer;

begin
  // Принудительно устанавливаем кодовую страницу консоли на UTF-8
  SetConsoleOutputCP(65001);
  // Для ввода русских букв (не обязательно, но можно)
  // SetConsoleCP(65001);

  InitList;
  MenuPos := secAddFirst;
  for i := 1 to 6 do
    Done[i] := false;
  Control;
  ClearList;
  clrscr;
end.
