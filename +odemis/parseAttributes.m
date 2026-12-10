function attributes = parseAttributes(node)
attributes = [];
if node.hasAttributes
    theAttributes = node.getAttributes;
    numAttributes = theAttributes.getLength;
    attributes = struct('Name', {}, 'Value', {});
    for i = 1:numAttributes
        attrib = theAttributes.item(i - 1);
        attributes(i).Name = char(attrib.getName);
        attributes(i).Value = char(attrib.getValue);
    end
end
end
