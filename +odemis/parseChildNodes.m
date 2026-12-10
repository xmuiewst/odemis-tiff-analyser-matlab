function children = parseChildNodes(node)
children = [];
if node.hasChildNodes
    childNodes = node.getChildNodes;
    numChildNodes = childNodes.getLength;
    children = struct('Name', {}, 'Attributes', {}, 'Data', {}, 'Children', {});

    for i = 1:numChildNodes
        theChild = childNodes.item(i - 1);
        if theChild.getNodeType == theChild.ELEMENT_NODE
            children(i) = odemis.makeStructFromNode(theChild);
        end
    end
end
end
